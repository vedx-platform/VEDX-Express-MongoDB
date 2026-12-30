import { cacheService } from '../../../../shared/services/cache.service.js';
import { SESSION_CONSTANTS } from './session.constants.js';
import type {
  CachedSessionDto,
  ActiveSessionListResponseDto,
  SessionResponseDto,
} from './session.dto.js';

export class SessionCache {
  /* ==================== TOKEN OPERATIONS ==================== */

  static async cacheSession(
    tokenHash: string,
    sessionDoc: CachedSessionDto,
    ttlSeconds: number = SESSION_CONSTANTS.IDLE_TIMEOUT_SECONDS,
  ): Promise<boolean> {
    return cacheService.set(
      SESSION_CONSTANTS.CACHE_NAMESPACE,
      `token:${tokenHash}`,
      sessionDoc,
      ttlSeconds,
    );
  }

  static async getSession(tokenHash: string): Promise<CachedSessionDto | null> {
    return cacheService.get<CachedSessionDto>(
      SESSION_CONSTANTS.CACHE_NAMESPACE,
      `token:${tokenHash}`,
    );
  }

  static async refreshSessionTtl(tokenHash: string, ttlSeconds: number): Promise<boolean> {
    return cacheService.expire(SESSION_CONSTANTS.CACHE_NAMESPACE, `token:${tokenHash}`, ttlSeconds);
  }

  static async linkSessionToUser(userId: string, tokenHash: string): Promise<boolean> {
    // Memory leak fix: Automatically attach MAX_LIFETIME_SECONDS TTL to the user sessions Set
    const added = await cacheService.sAdd(
      SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE,
      userId,
      tokenHash,
      SESSION_CONSTANTS.MAX_LIFETIME_SECONDS,
    );
    return added > 0;
  }

  static async revokeSession(tokenHash: string, userId?: string | null): Promise<boolean> {
    await cacheService.del(SESSION_CONSTANTS.CACHE_NAMESPACE, `token:${tokenHash}`);
    if (userId) {
      await cacheService.sRem(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId, tokenHash);
    }
    return true;
  }

  static async getUserSessionTokens(userId: string): Promise<string[]> {
    return cacheService.sMembers(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId);
  }

  static async revokeAllUserSessions(userId: string): Promise<boolean> {
    const tokenHashes = await this.getUserSessionTokens(userId);
    if (tokenHashes.length > 0) {
      await cacheService.delMany(
        SESSION_CONSTANTS.CACHE_NAMESPACE,
        tokenHashes.map((h) => `token:${h}`),
      );
    }
    await cacheService.del(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId);
    return true;
  }

  static async batchEvictTokens(tokenHashes: string[], userId?: string): Promise<boolean> {
    if (tokenHashes.length === 0) return true;
    await cacheService.delMany(
      SESSION_CONSTANTS.CACHE_NAMESPACE,
      tokenHashes.map((h) => `token:${h}`),
    );
    if (userId) {
      await cacheService.sRem(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId, tokenHashes);
    }
    return true;
  }

  /* ==================== ACTIVE SESSIONS LIST CACHING ==================== */

  static async cacheActiveSessions(
    userId: string,
    sessionsData: ActiveSessionListResponseDto,
    ttlSeconds: number = SESSION_CONSTANTS.ACTIVE_SESSIONS_TTL_SECONDS,
  ): Promise<boolean> {
    return cacheService.set(
      SESSION_CONSTANTS.ACTIVE_SESSIONS_NAMESPACE,
      userId,
      sessionsData,
      ttlSeconds,
    );
  }

  static async getActiveSessions(userId: string): Promise<ActiveSessionListResponseDto | null> {
    return cacheService.get<ActiveSessionListResponseDto>(
      SESSION_CONSTANTS.ACTIVE_SESSIONS_NAMESPACE,
      userId,
    );
  }

  static async invalidateActiveSessions(userId: string): Promise<boolean> {
    return cacheService.del(SESSION_CONSTANTS.ACTIVE_SESSIONS_NAMESPACE, userId);
  }

  /* ==================== SESSION BY ID CACHING ==================== */

  static async cacheSessionById(
    sessionId: string,
    sessionDoc: CachedSessionDto | SessionResponseDto,
    ttlSeconds: number = SESSION_CONSTANTS.SESSION_ID_TTL_SECONDS,
  ): Promise<boolean> {
    return cacheService.set(
      SESSION_CONSTANTS.SESSION_ID_NAMESPACE,
      sessionId,
      sessionDoc,
      ttlSeconds,
    );
  }

  static async getSessionById(sessionId: string): Promise<CachedSessionDto | null> {
    return (await cacheService.get<CachedSessionDto | SessionResponseDto>(
      SESSION_CONSTANTS.SESSION_ID_NAMESPACE,
      sessionId,
    )) as CachedSessionDto | null;
  }

  static async invalidateSessionById(sessionId: string): Promise<boolean> {
    return cacheService.del(SESSION_CONSTANTS.SESSION_ID_NAMESPACE, sessionId);
  }
}
