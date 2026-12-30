import crypto from 'crypto';
import { SessionRepository } from './session.repository.js';
import { SessionMapper } from './session.mapper.js';
import { SessionCache } from './session.cache.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { logger } from '../../../../shared/observability/index.js';
import { SessionStatus, SESSION_CONSTANTS } from './session.constants.js';
import { OrganizationStatus } from '../../tenant/organization/organization.constants.js';
import { CampusStatus } from '../../tenant/campus/campus.constants.js';
import { MembershipStatus } from '../../tenant/membership/membership.constants.js';
import type {
  SessionResponseDto,
  ActiveSessionListResponseDto,
  SessionActionResultDto,
  StatefulSessionInputDto,
  StatefulSessionResponseDto,
  CachedSessionDto,
} from './session.dto.js';

const emitSocketPermissionsUpdate = async (
  userId: string,
  data: Record<string, unknown>,
): Promise<void> => {
  try {
    const socketModule = await import('../../../../infrastructure/sockets/index.js');
    const io = socketModule.default?.getIO?.();
    if (io) {
      io.to(userId).emit('auth:permissions:update', data);
      logger.info(`⚡ Broadcasted auth:permissions:update to user room: ${userId}`);
    }
  } catch (err: any) {
    logger.warn(`Could not emit socket permissions update: ${err.message}`);
  }
};

export class SessionService {
  /* ==================== TWO-TIER VALIDATION & ACTIVITY TRACKING ==================== */

  /**
   * Fast-path session validation via Redis with DB fallback resilience and sliding window expiration.
   */
  static async validateSessionByTokenHash(
    tokenHash: string,
    _ip: string = '',
  ): Promise<CachedSessionDto | null> {
    const nowMs = Date.now();

    // 1. Tier 1: Redis Cache Lookup
    let cached = await SessionCache.getSession(tokenHash);

    // 2. Tier 2: Resilient PostgreSQL DB Fallback on Cache Miss / Restart
    if (!cached) {
      const row = await SessionRepository.findByTokenHash(tokenHash);
      if (!row) return null;

      const rowExpiryMs = new Date(row.expiresAt).getTime();
      if (nowMs > rowExpiryMs) {
        await SessionRepository.updateStatus(row.id, SessionStatus.EXPIRED);
        return null;
      }

      cached = SessionMapper.toCachedDto(row);
      const remainingTtlSeconds = Math.max(1, Math.floor((rowExpiryMs - nowMs) / 1000));
      await SessionCache.cacheSession(tokenHash, cached, remainingTtlSeconds);
      await SessionCache.linkSessionToUser(cached.userId, tokenHash);
    }

    // 3. Expiration Check
    if (nowMs > cached.expiresAt) {
      await SessionRepository.updateStatus(cached.id, SessionStatus.EXPIRED);
      await SessionCache.revokeSession(tokenHash, cached.userId);
      await SessionCache.invalidateSessionById(cached.id);
      return null;
    }

    // 4. Inactivity & Sliding Expiration Refresh (Throttled write-back)
    const timeSinceLastActivity = nowMs - cached.lastActivityAt;
    if (timeSinceLastActivity >= SESSION_CONSTANTS.ACTIVITY_UPDATE_INTERVAL_SECONDS * 1000) {
      const idleLimit = nowMs + SESSION_CONSTANTS.IDLE_TIMEOUT_SECONDS * 1000;
      const maxCeiling = cached.createdAt + SESSION_CONSTANTS.MAX_LIFETIME_SECONDS * 1000;
      const newExpiresAtMs = Math.min(idleLimit, maxCeiling);
      const newTtlSeconds = Math.max(1, Math.floor((newExpiresAtMs - nowMs) / 1000));

      cached.lastActivityAt = nowMs;
      cached.expiresAt = newExpiresAtMs;

      // Update in Redis
      await SessionCache.cacheSession(tokenHash, cached, newTtlSeconds);

      // Asynchronously persist updated timestamps to PostgreSQL
      SessionRepository.updateActivity(cached.id, new Date(nowMs), new Date(newExpiresAtMs)).catch(
        (err: any) => {
          logger.error(
            `[SessionService] Background activity sync failed for session ${cached!.id}: ${err.message}`,
          );
        },
      );
    }

    return cached;
  }

  /* ==================== SESSION RETRIEVAL ==================== */

  static async getById(id: string): Promise<SessionResponseDto> {
    const cached = await SessionCache.getSessionById(id);
    if (cached) {
      return {
        id: cached.id,
        userId: cached.userId,
        isAdmin: cached.isAdmin,
        membershipId: cached.membershipId,
        roleId: cached.roleId,
        organizationId: cached.organizationId,
        campusId: cached.campusId,
        deviceId: cached.deviceId,
        deviceName: cached.deviceName,
        ipAddress: cached.ipAddress,
        status: cached.status,
        lastActivityAt: new Date(cached.lastActivityAt).toISOString(),
        expiresAt: new Date(cached.expiresAt).toISOString(),
        createdAt: new Date(cached.createdAt).toISOString(),
      };
    }

    const row = await SessionRepository.findById(id);
    if (!row) {
      throw new AppError('Session not found', STATUS_CODES.NOT_FOUND);
    }

    const dto = SessionMapper.toDto(row);
    await SessionCache.cacheSessionById(id, dto);
    return dto;
  }

  static async getUserSessions(userId: string): Promise<SessionResponseDto[]> {
    const rows = await SessionRepository.findByUserId(userId);
    return rows.map(SessionMapper.toDto);
  }

  static async getActiveSessions(userId: string): Promise<ActiveSessionListResponseDto> {
    const cached = await SessionCache.getActiveSessions(userId);
    if (cached) return cached;

    const rows = await SessionRepository.findActiveByUserId(userId);
    const result: ActiveSessionListResponseDto = {
      sessions: rows.map(SessionMapper.toDto),
      count: rows.length,
    };

    await SessionCache.cacheActiveSessions(userId, result);
    return result;
  }

  static async getSession(sessionId: string): Promise<CachedSessionDto> {
    const cached = await SessionCache.getSessionById(sessionId);
    if (cached && 'tokenHash' in cached) return cached as CachedSessionDto;

    const row = await SessionRepository.findById(sessionId);
    if (!row) {
      throw new AppError('Session not found', STATUS_CODES.NOT_FOUND);
    }

    const cachedDto = SessionMapper.toCachedDto(row);
    await SessionCache.cacheSessionById(sessionId, cachedDto);
    return cachedDto;
  }

  /* ==================== SESSION CREATION ==================== */

  static async createStatefulSession(
    params: StatefulSessionInputDto,
  ): Promise<StatefulSessionResponseDto> {
    const userId = String(params.userId);

    // Enforce max active sessions limit
    const activeCount = await SessionRepository.countActive({
      userId,
      membershipId: params.membershipId,
    });

    if (activeCount >= SESSION_CONSTANTS.MAX_SESSIONS_PER_USER) {
      const oldest = await SessionRepository.findOldestActive({
        userId,
        membershipId: params.membershipId,
      });

      if (oldest) {
        await SessionRepository.revokeSession(oldest.id);
        await SessionCache.revokeSession(oldest.tokenHash, oldest.userId);
        await SessionCache.invalidateSessionById(oldest.id);
        await SessionCache.invalidateActiveSessions(oldest.userId);
      }
    }

    // Generate high-entropy opaque token and its SHA-256 hash
    const rawToken =
      SESSION_CONSTANTS.TOKEN_PREFIX +
      crypto.randomBytes(SESSION_CONSTANTS.TOKEN_BYTE_LENGTH).toString('base64url');
    const tokenHash = crypto.createHash('sha256').update(rawToken).digest('hex');

    const now = new Date();
    const expiresAt = new Date(now.getTime() + SESSION_CONSTANTS.IDLE_TIMEOUT_SECONDS * 1000);

    const session = await SessionRepository.create({
      userId,
      tokenHash,
      isAdmin: params.isAdmin ?? false,
      membershipId: params.membershipId || null,
      roleId: params.roleId || null,
      organizationId: params.organizationId || null,
      campusId: params.campusId || null,
      deviceId: params.deviceId || 'unknown',
      deviceName: params.deviceName || 'browser',
      ipAddress: params.ipAddress || null,
      userAgent: params.userAgent || null,
      status: SessionStatus.ACTIVE,
      permissions: params.permissions || '0',
      organizationPermissions: params.organizationPermissions || {},
      lastActivityAt: now,
      expiresAt,
    });

    const sessionDoc = SessionMapper.toCachedDto(session, params.organizationPermissions);

    await SessionCache.cacheSession(tokenHash, sessionDoc, SESSION_CONSTANTS.IDLE_TIMEOUT_SECONDS);
    await SessionCache.linkSessionToUser(userId, tokenHash);
    await SessionCache.invalidateActiveSessions(userId);

    return { sessionDoc, token: rawToken };
  }

  /* ==================== MEMBERSHIP IN-PLACE MUTATION ==================== */

  static async switchMembershipContext(
    sessionId: string,
    params: {
      membershipId: string;
      organizationId: string;
      campusId: string;
      roleId: string;
      permissions: string;
    },
  ): Promise<CachedSessionDto> {
    const now = new Date();
    const expiresAt = new Date(now.getTime() + SESSION_CONSTANTS.IDLE_TIMEOUT_SECONDS * 1000);

    const updatedRow = await SessionRepository.updateContext(sessionId, {
      ...params,
      lastActivityAt: now,
      expiresAt,
    });

    if (!updatedRow) {
      throw new AppError('Session not found', STATUS_CODES.NOT_FOUND);
    }

    const cachedDto = SessionMapper.toCachedDto(updatedRow);

    await SessionCache.cacheSession(
      updatedRow.tokenHash,
      cachedDto,
      SESSION_CONSTANTS.IDLE_TIMEOUT_SECONDS,
    );
    await SessionCache.invalidateSessionById(sessionId);
    await SessionCache.invalidateActiveSessions(updatedRow.userId);

    // Broadcast real-time permission update to the user's active sockets
    await emitSocketPermissionsUpdate(updatedRow.userId, {
      permissions: updatedRow.permissions,
      isAdmin: updatedRow.isAdmin,
    });

    return cachedDto;
  }

  /* ==================== SESSION REVOCATION & LOGOUT ==================== */

  static async revokeSession(id: string): Promise<void> {
    const s = await SessionRepository.findById(id);
    if (!s) {
      throw new AppError('Session not found', STATUS_CODES.NOT_FOUND);
    }

    await SessionRepository.revokeSession(id);
    await SessionCache.revokeSession(s.tokenHash, s.userId);
    await SessionCache.invalidateSessionById(id);
    await SessionCache.invalidateActiveSessions(s.userId);
  }

  static async revokeSessionById(
    userId: string,
    sessionId: string,
  ): Promise<SessionActionResultDto> {
    const s = await SessionRepository.findById(sessionId);
    if (!s || s.userId !== userId) {
      throw new AppError('Session not found', STATUS_CODES.NOT_FOUND);
    }

    await this.revokeSession(sessionId);
    return { success: true };
  }

  static async logoutSession(tokenHash?: string): Promise<SessionActionResultDto> {
    if (tokenHash) {
      const session =
        (await SessionCache.getSession(tokenHash)) ||
        (await SessionRepository.findByTokenHash(tokenHash));

      if (session) {
        await SessionRepository.revokeSession(session.id);
        await SessionCache.revokeSession(tokenHash, session.userId);
        await SessionCache.invalidateSessionById(session.id);
        await SessionCache.invalidateActiveSessions(session.userId);
      }
    }
    return { success: true };
  }

  static async logoutAllUserSessions(userId: string): Promise<SessionActionResultDto> {
    await SessionRepository.revokeAllForUser(userId);
    await SessionCache.revokeAllUserSessions(userId);
    await SessionCache.invalidateActiveSessions(userId);
    return { success: true };
  }

  static async revokeAllOtherUserSessions(
    userId: string,
    currentTokenHash: string,
  ): Promise<SessionActionResultDto> {
    const current =
      (await SessionCache.getSession(currentTokenHash)) ||
      (await SessionRepository.findByTokenHash(currentTokenHash));
    if (!current) return { success: false };

    await SessionRepository.revokeAllForUser(userId, current.id);
    await SessionCache.invalidateActiveSessions(userId);

    const tokenHashes = await SessionCache.getUserSessionTokens(userId);
    const toEvict = tokenHashes.filter((h) => h !== currentTokenHash);
    await SessionCache.batchEvictTokens(toEvict, userId);

    return { success: true };
  }

  static async revokeSessionByDeviceAndMembership(
    userId: string,
    membershipId: string,
    deviceId: string,
  ): Promise<void> {
    const existing = await SessionRepository.findByDeviceAndMembership(
      userId,
      membershipId,
      deviceId,
    );
    if (existing) {
      await this.revokeSession(existing.id);
    }
  }

  /* ==================== CASCADING STATUS UPDATES ==================== */

  static async updateOrganizationSessions(
    organizationId: string,
    status: OrganizationStatus | SessionStatus,
  ): Promise<number> {
    let mappedStatus: SessionStatus = SessionStatus.REVOKED;
    if (status === OrganizationStatus.ACTIVE || status === SessionStatus.ACTIVE) {
      mappedStatus = SessionStatus.ACTIVE;
    } else if (status === OrganizationStatus.SUSPENDED) {
      mappedStatus = SessionStatus.ORG_SUSPENDED;
    } else if (status === OrganizationStatus.BLOCKED) {
      mappedStatus = SessionStatus.ORG_BLOCKED;
    }

    const affected = await SessionRepository.updateStatusByOrganizationId(
      organizationId,
      mappedStatus,
    );
    const tokenHashes = affected.map((s) => s.tokenHash);
    await SessionCache.batchEvictTokens(tokenHashes);

    for (const session of affected) {
      await SessionCache.invalidateSessionById(session.id);
      await SessionCache.invalidateActiveSessions(session.userId);
    }
    logger.info(
      `[SessionService] Updated status to ${mappedStatus} for ${affected.length} sessions of organization ${organizationId}`,
    );
    return affected.length;
  }

  static async updateCampusSessions(
    campusId: string,
    status: CampusStatus | SessionStatus,
  ): Promise<number> {
    let mappedStatus: SessionStatus = SessionStatus.REVOKED;
    if (status === CampusStatus.ACTIVE || status === SessionStatus.ACTIVE) {
      mappedStatus = SessionStatus.ACTIVE;
    } else if (status === CampusStatus.INACTIVE || status === CampusStatus.SUSPENDED) {
      mappedStatus = SessionStatus.CAMPUS_SUSPENDED;
    }

    const affected = await SessionRepository.updateStatusByCampusId(campusId, mappedStatus);
    const tokenHashes = affected.map((s) => s.tokenHash);
    await SessionCache.batchEvictTokens(tokenHashes);

    for (const session of affected) {
      await SessionCache.invalidateSessionById(session.id);
      await SessionCache.invalidateActiveSessions(session.userId);
    }
    logger.info(
      `[SessionService] Updated status to ${mappedStatus} for ${affected.length} sessions of campus ${campusId}`,
    );
    return affected.length;
  }

  static async updateMembershipSessions(
    membershipId: string,
    status: MembershipStatus | SessionStatus,
  ): Promise<number> {
    let mappedStatus: SessionStatus = SessionStatus.REVOKED;
    if (status === MembershipStatus.ACTIVE || status === SessionStatus.ACTIVE) {
      mappedStatus = SessionStatus.ACTIVE;
    } else if (status === MembershipStatus.SUSPENDED) {
      mappedStatus = SessionStatus.MEMBERSHIP_SUSPENDED;
    } else if (status === MembershipStatus.REVOKED || status === MembershipStatus.REJECTED) {
      mappedStatus = SessionStatus.REVOKED;
    }

    const affected = await SessionRepository.updateStatusByMembershipId(membershipId, mappedStatus);
    const tokenHashes = affected.map((s) => s.tokenHash);
    await SessionCache.batchEvictTokens(tokenHashes);

    for (const session of affected) {
      await SessionCache.invalidateSessionById(session.id);
      await SessionCache.invalidateActiveSessions(session.userId);
    }
    logger.info(
      `[SessionService] Updated status to ${mappedStatus} for ${affected.length} sessions of membership ${membershipId}`,
    );
    return affected.length;
  }

  static async updateUserSessionStatuses(
    userId: string,
    membershipId: string | null,
    status: SessionStatus | string,
  ): Promise<boolean> {
    const affected = await SessionRepository.updateStatusByUserId(
      userId,
      status as SessionStatus,
      membershipId,
    );
    const tokenHashes = affected.map((s) => s.tokenHash);
    await SessionCache.batchEvictTokens(tokenHashes, userId);

    for (const session of affected) {
      await SessionCache.invalidateSessionById(session.id);
      await SessionCache.invalidateActiveSessions(session.userId);
    }
    return affected.length > 0;
  }

  /* ==================== PERMISSIONS PROPAGATION ==================== */

  static async pushGlobalPermUpdate(userId: string): Promise<boolean> {
    try {
      const { PermissionService, serializeGrants } = await import('../permission/index.js');
      const userPerms = await PermissionService.getRawPermissions(userId);
      const newOrgPerms = serializeGrants(userPerms.organizationPermissions);

      const sessions = await SessionRepository.findByUserId(userId);
      const tokenHashes: string[] = [];

      for (const session of sessions) {
        const mid = session.membershipId;
        const membership = mid
          ? userPerms.memberships.find((m: any) => String(m.membershipId) === String(mid))
          : undefined;
        const newPerm = membership?.computed ?? userPerms.global;

        await SessionRepository.updatePermissions(session.id, newPerm, newOrgPerms);
        await SessionCache.invalidateSessionById(session.id);
        tokenHashes.push(session.tokenHash);
      }

      // Evict cached session tokens so next request re-caches latest permissions
      await SessionCache.batchEvictTokens(tokenHashes);
      await SessionCache.invalidateActiveSessions(userId);
      await emitSocketPermissionsUpdate(userId, { permissions: userPerms.global });
      return sessions.length > 0;
    } catch (err: any) {
      logger.error(
        `[SessionService] pushGlobalPermUpdate failed for user ${userId}: ${err.message}`,
      );
      return false;
    }
  }

  static async pushMembershipPermUpdate(membershipId: string, computed: string): Promise<boolean> {
    try {
      const sessions = await SessionRepository.findByMembershipId(membershipId);
      const tokenHashes: string[] = [];

      for (const session of sessions) {
        await SessionRepository.updatePermissions(session.id, computed);
        await SessionCache.invalidateSessionById(session.id);
        tokenHashes.push(session.tokenHash);
        await SessionCache.invalidateActiveSessions(session.userId);
        await emitSocketPermissionsUpdate(session.userId, { permissions: computed });
      }

      await SessionCache.batchEvictTokens(tokenHashes);
      return sessions.length > 0;
    } catch (err: any) {
      logger.error(
        `[SessionService] pushMembershipPermUpdate failed for membership ${membershipId}: ${err.message}`,
      );
      return false;
    }
  }

  static async pushOrganizationGrantUpdate(
    userId: string,
    organizationId: string,
  ): Promise<boolean> {
    try {
      const { PermissionService, serializeGrants } = await import('../permission/index.js');
      const userPerms = await PermissionService.getRawPermissions(userId);
      const newOrganizationPermissions = serializeGrants(userPerms.organizationPermissions);

      const sessions = await SessionRepository.findByUserId(userId);
      const tokenHashes: string[] = [];

      for (const session of sessions) {
        if (session.organizationId === organizationId) {
          const mid = session.membershipId;
          const membership = mid
            ? userPerms.memberships.find((m: any) => String(m.membershipId) === String(mid))
            : undefined;
          const newPerm = membership?.computed ?? session.permissions;
          await SessionRepository.updatePermissions(
            session.id,
            newPerm,
            newOrganizationPermissions,
          );
        } else {
          await SessionRepository.updatePermissions(
            session.id,
            session.permissions,
            newOrganizationPermissions,
          );
        }
        await SessionCache.invalidateSessionById(session.id);
        tokenHashes.push(session.tokenHash);
      }

      await SessionCache.batchEvictTokens(tokenHashes);
      await SessionCache.invalidateActiveSessions(userId);
      await emitSocketPermissionsUpdate(userId, {
        organizationPermissions: newOrganizationPermissions,
      });
      return sessions.length > 0;
    } catch (err: any) {
      logger.error(
        `[SessionService] pushOrganizationGrantUpdate failed for user ${userId}, organization ${organizationId}: ${err.message}`,
      );
      return false;
    }
  }

  static async updateUserSessionPermissions(
    userId: string,
    _permissions: string,
  ): Promise<boolean> {
    return this.pushGlobalPermUpdate(userId);
  }
}

export default SessionService;
