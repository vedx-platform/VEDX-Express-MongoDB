import { PermissionCache } from './permission.cache.js';
import { permissionEmitter } from './permission.events.js';
import { computeEffective, serializeGrants } from './permission.engine.js';
import { validateMaskStructure } from './permission.guard.js';
import {
  PermissionCategory,
  PERMISSION_CONSTANTS,
  PERMISSION_EVENTS,
} from './permission.constants.js';
import { PermissionRepository } from './permission.repository.js';
import { PermissionMapper } from './permission.mapper.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { logger } from '../../../../shared/observability/index.js';
import { OrganizationService, toOrganizationMiniDTO } from '../../tenant/organization/index.js';
import { MembershipService, toMembershipMiniDTO } from '../../tenant/membership/index.js';
import { CampusService, toCampusMiniDTO } from '../../tenant/campus/index.js';
import { RoleService, toRoleMiniDTO } from '../../tenant/role/index.js';
import { UserService, UserStatus } from '../user/index.js';
import type {
  MembershipPermissionItem,
  MembershipParam,
  UserPermissions,
  PermissionCheckInput,
} from './permission.types.js';
import type {
  GlobalPermissionsResponseDto,
  MembershipPermissionsResponseDto,
  OrganizationPermissionsResponseDto,
  PermissionCheckDto,
  UserPermissionsResponseDto,
} from './permission.dto.js';

// ─── INTERNAL HELPERS ────────────────────────────────────────────────────────

/** Recompute computed for ONE membership entry in-place */
const _recomputeOne = (userPerms: UserPermissions, membership: MembershipPermissionItem): void => {
  membership.computed = computeEffective({
    global: userPerms.global,
    organizationPermissions: userPerms.organizationPermissions,
    membershipPermissions: membership.permissions,
    organizationId: membership.organizationId,
  });
};

/** Recompute computed for ALL memberships in-place */
const _recomputeAll = (userPerms: UserPermissions): void => {
  for (const membership of userPerms.memberships) {
    _recomputeOne(userPerms, membership);
  }
};

/** Recompute computed for all memberships belonging to a given organization */
const _recomputeForOrganization = (userPerms: UserPermissions, organizationId: string): void => {
  for (const membership of userPerms.memberships) {
    if (membership.organizationId === organizationId) {
      _recomputeOne(userPerms, membership);
    }
  }
};

/**
 * Executes an update function on UserPermissions, retrying in case of concurrent collisions.
 */
const _updatePermissionsWithRetry = async (
  userId: string,
  updateFn: (userPerms: UserPermissions) => void | Promise<void>,
): Promise<UserPermissions> => {
  const uid = String(userId);
  const maxRetries = PERMISSION_CONSTANTS.MAX_RETRY_ATTEMPTS;
  let attempt = 0;

  while (true) {
    attempt++;
    const row = await PermissionRepository.findByUserId(uid);
    if (!row) {
      throw new AppError('User permissions not found', STATUS_CODES.NOT_FOUND);
    }

    const userPerms = PermissionMapper.toUserPermissions(row);

    try {
      await updateFn(userPerms);
      const updatedRow = await PermissionRepository.update(
        uid,
        {
          global: userPerms.global,
          organizationPermissions: userPerms.organizationPermissions,
          memberships: userPerms.memberships,
        },
        new Date(row.updatedAt),
      );

      if (!updatedRow) {
        if (attempt < maxRetries) {
          logger.warn(
            `[PermissionService] Concurrency collision updating permissions for user ${uid} (attempt ${attempt}/${maxRetries}). Retrying...`,
          );
          continue;
        }
        throw new AppError(
          'Failed to update permissions due to concurrent modifications. Please retry.',
          STATUS_CODES.CONFLICT,
        );
      }

      await PermissionCache.invalidateUserPermissions(uid);
      return userPerms;
    } catch (err: unknown) {
      if (
        err instanceof AppError &&
        err.statusCode === STATUS_CODES.CONFLICT &&
        attempt < maxRetries
      ) {
        continue;
      }
      if (
        attempt < maxRetries &&
        !(err instanceof AppError && err.statusCode === STATUS_CODES.NOT_FOUND)
      ) {
        logger.warn(
          `[PermissionService] Collision updating permissions for user ${uid} (attempt ${attempt}/${maxRetries}). Retrying...`,
        );
        continue;
      }
      throw err;
    }
  }
};

// ─── SERVICE CLASS ───────────────────────────────────────────────────────────

export class PermissionService {
  /**
   * Evaluate if a user bitmask satisfies the required bitmask.
   */
  static evaluateBitmask(userBitmask: string, requiredBitmask: string): boolean {
    try {
      const userBits = BigInt(userBitmask);
      const reqBits = BigInt(requiredBitmask);
      return (userBits & reqBits) === reqBits;
    } catch {
      return false;
    }
  }

  /**
   * Evaluates bitmask and returns formatted DTO.
   */
  static checkPermission(input: PermissionCheckInput): PermissionCheckDto {
    const userBitmask = String(input.userBitmask ?? input.permissions ?? '0');
    const requiredBitmask = String(input.requiredBitmask ?? input.requiredBit ?? '0');
    const hasAccess = PermissionService.evaluateBitmask(userBitmask, requiredBitmask);
    return PermissionMapper.toCheckDto({ hasAccess, bitmask: userBitmask }, requiredBitmask);
  }

  /**
   * Retrieves permissions bitmask for a role, with caching.
   */
  static async getRoleBitmask(roleId: string): Promise<string> {
    const cached = await PermissionCache.getRole(roleId);
    if (cached) return cached;

    const bitmask = await PermissionRepository.getRoleBitmask(roleId);
    const result = bitmask || '0';
    await PermissionCache.setRole(roleId, result);
    return result;
  }

  /**
   * Get raw user permissions (cached or database row).
   */
  static async getRawPermissions(userId: string): Promise<UserPermissions> {
    const uid = String(userId);

    const cached = await PermissionCache.getUserPermissions(uid);
    if (cached) return cached;

    const row = await PermissionRepository.findByUserId(uid);
    if (!row) {
      throw new AppError(
        'User permissions not found — ensure permissions record was created on registration',
        STATUS_CODES.INTERNAL_SERVER_ERROR,
      );
    }

    const userPerms = PermissionMapper.toUserPermissions(row);
    await PermissionCache.setUserPermissions(uid, userPerms);
    return userPerms;
  }

  /**
   * Get populated user permissions with mini DTO references.
   */
  static async getUserPermissions(userId: string): Promise<UserPermissionsResponseDto> {
    const rawPerms = await PermissionService.getRawPermissions(String(userId));

    const memberships = rawPerms.memberships || [];
    const organizationPermissions = rawPerms.organizationPermissions || {};
    const organizationPermissionEntries = Object.entries(organizationPermissions);

    const userIds = [rawPerms.userId];
    const membershipIds = memberships.map((membership) => membership.membershipId);
    const organizationIds = [
      ...memberships.map((membership) => membership.organizationId),
      ...Object.keys(organizationPermissions),
    ];
    const campusIds = memberships.map((membership) => membership.campusId);
    const roleIds = memberships.map((membership) => membership.roleId);

    const [usersMap, membershipsMap, organizationsMap, campusesMap, rolesMap] = await Promise.all([
      UserService.getMiniById(userIds) as Promise<Record<string, any>>,
      MembershipService.getMiniById(membershipIds) as Promise<Record<string, any>>,
      OrganizationService.getMiniById(organizationIds) as Promise<Record<string, any>>,
      CampusService.getMiniById(campusIds) as Promise<Record<string, any>>,
      RoleService.getMiniById(roleIds) as Promise<Record<string, any>>,
    ]);

    const userDTO = usersMap[rawPerms.userId] || {
      id: rawPerms.userId,
      name: 'Unknown',
      username: 'unknown',
      status: UserStatus.ACTIVE,
      isVerified: false,
      avatarUrl: null,
    };

    const organizationPermissionsDTO = organizationPermissionEntries.map(
      ([organizationId, permissions]) => ({
        organization:
          organizationsMap[organizationId] || toOrganizationMiniDTO({ id: organizationId }),
        permissions: String(permissions),
      }),
    );

    const membershipsDTO = memberships.map((membership) => {
      const rId = membership.roleId;
      return {
        membership:
          membershipsMap[membership.membershipId] ||
          toMembershipMiniDTO({ id: membership.membershipId }),
        organization:
          organizationsMap[membership.organizationId] ||
          toOrganizationMiniDTO({ id: membership.organizationId }),
        campus: campusesMap[membership.campusId] || toCampusMiniDTO({ id: membership.campusId }),
        role: rolesMap[rId] || toRoleMiniDTO({ id: rId }),
        permissions: membership.permissions,
        computed: membership.computed,
      };
    });

    return {
      id: rawPerms.id,
      user: userDTO,
      global: rawPerms.global,
      organizationPermissions: organizationPermissionsDTO,
      memberships: membershipsDTO,
      updatedAt: rawPerms.updatedAt
        ? new Date(rawPerms.updatedAt).toISOString()
        : new Date().toISOString(),
    };
  }

  /**
   * Get the effective permission bitmask for a user (and optional membership).
   * Resolved strictly from user permissions (global, organization permissions,
   * and membership permissions) without resolving against external role templates.
   */
  static async getEffectivePermissions(
    userId: string,
    membershipId?: string | null,
  ): Promise<string> {
    const userPerms = await PermissionService.getRawPermissions(String(userId));
    if (!membershipId) {
      return userPerms.global || '0';
    }

    const membership = userPerms.memberships?.find(
      (membership) => membership.membershipId === String(membershipId),
    );
    if (!membership) {
      return userPerms.global || '0';
    }

    if (membership.computed && membership.computed !== '0') {
      return membership.computed;
    }

    return computeEffective({
      global: userPerms.global,
      organizationPermissions: userPerms.organizationPermissions,
      membershipPermissions: membership.permissions,
      organizationId: membership.organizationId,
    });
  }

  /**
   * Get the user's global permission mask.
   */
  static async getGlobalPermissions(userId: string): Promise<GlobalPermissionsResponseDto> {
    const userPerms = await PermissionService.getRawPermissions(String(userId));
    return { permissions: userPerms.global };
  }

  /**
   * Set the user's global permission mask.
   */
  static async setGlobalPermissions(userId: string, mask: string): Promise<void> {
    validateMaskStructure(mask, PermissionCategory.USER);

    const uid = String(userId);
    await _updatePermissionsWithRetry(uid, (userPerms) => {
      userPerms.global = mask;
      _recomputeAll(userPerms);
    });

    permissionEmitter.emit(PERMISSION_EVENTS.GLOBAL_CHANGED, {
      userId: uid,
      newGlobal: mask,
    });

    logger.info(`[PermissionService] Updated global permissions for user ${uid}`);
  }

  /**
   * Get explicit organization permissions for a user.
   */
  static async getOrganizationPermissions(
    userId: string,
    organizationId: string,
  ): Promise<OrganizationPermissionsResponseDto> {
    const userPerms = await PermissionService.getRawPermissions(String(userId));
    const mask = userPerms.organizationPermissions?.[String(organizationId)];
    return { permissions: mask ?? '0' };
  }

  /**
   * Set explicit organization permissions for a user.
   */
  static async setOrganizationPermissions(
    userId: string,
    organizationId: string,
    mask: string,
  ): Promise<void> {
    validateMaskStructure(mask, PermissionCategory.MEMBERSHIP);

    const uid = String(userId);
    const oId = String(organizationId);

    await _updatePermissionsWithRetry(uid, (userPerms) => {
      userPerms.organizationPermissions[oId] = mask;
      _recomputeForOrganization(userPerms, oId);
    });

    permissionEmitter.emit(PERMISSION_EVENTS.ORGANIZATION_GRANT_CHANGED, {
      userId: uid,
      organizationId: oId,
      mask,
    });

    logger.info(
      `[PermissionService] Set organization grant for user ${uid} in organization ${oId}`,
    );
  }

  /**
   * Remove an explicit organization grant.
   */
  static async removeOrganizationPermissions(
    userId: string,
    organizationId: string,
  ): Promise<void> {
    const uid = String(userId);
    const oId = String(organizationId);

    await _updatePermissionsWithRetry(uid, (userPerms) => {
      delete userPerms.organizationPermissions[oId];
      _recomputeForOrganization(userPerms, oId);
    });

    permissionEmitter.emit(PERMISSION_EVENTS.ORGANIZATION_GRANT_CHANGED, {
      userId: uid,
      organizationId: oId,
      mask: null,
    });

    logger.info(
      `[PermissionService] Removed organization grant for user ${uid} in organization ${oId}`,
    );
  }

  /**
   * Get a membership's custom permissions mask.
   */
  static async getMembershipPermissions(
    userId: string,
    membershipId: string,
  ): Promise<MembershipPermissionsResponseDto> {
    const userPerms = await PermissionService.getRawPermissions(String(userId));
    const mId = String(membershipId);
    const membership = userPerms.memberships.find((m) => m.membershipId === mId);

    return {
      permissions: membership ? membership.permissions : '0',
    };
  }

  /**
   * Set standalone permissions for one membership.
   */
  static async setMembershipPermissions(membershipId: string, mask: string): Promise<void> {
    validateMaskStructure(mask, PermissionCategory.MEMBERSHIP);

    const mId = String(membershipId);
    const initialPermRow = await PermissionRepository.findByMembershipId(mId);
    if (!initialPermRow) {
      throw new AppError('Permissions record not found for membership', STATUS_CODES.NOT_FOUND);
    }

    let finalComputed = '0';

    await _updatePermissionsWithRetry(initialPermRow.userId, (userPerms) => {
      const entry = userPerms.memberships.find((m) => m.membershipId === mId);
      if (!entry) {
        throw new AppError(
          'Membership entry not found in permissions record',
          STATUS_CODES.NOT_FOUND,
        );
      }

      entry.permissions = mask;
      _recomputeOne(userPerms, entry);
      finalComputed = entry.computed;
    });

    permissionEmitter.emit(PERMISSION_EVENTS.MEMBERSHIP_CHANGED, {
      userId: initialPermRow.userId,
      membershipId: mId,
      computed: finalComputed,
    });

    logger.info(`[PermissionService] Updated permissions for membership ${mId}`);
  }

  /**
   * Remove a membership's custom permissions (reset back to '0').
   */
  static async removeMembershipPermissions(membershipId: string): Promise<void> {
    const mId = String(membershipId);
    const initialPermRow = await PermissionRepository.findByMembershipId(mId);
    if (!initialPermRow) {
      throw new AppError('Permissions record not found for membership', STATUS_CODES.NOT_FOUND);
    }

    let finalComputed = '0';

    await _updatePermissionsWithRetry(initialPermRow.userId, (userPerms) => {
      const entry = userPerms.memberships.find((m) => m.membershipId === mId);
      if (!entry) {
        throw new AppError(
          'Membership entry not found in permissions record',
          STATUS_CODES.NOT_FOUND,
        );
      }

      entry.permissions = '0';
      _recomputeOne(userPerms, entry);
      finalComputed = entry.computed;
    });

    permissionEmitter.emit(PERMISSION_EVENTS.MEMBERSHIP_CHANGED, {
      userId: initialPermRow.userId,
      membershipId: mId,
      computed: finalComputed,
    });

    logger.info(`[PermissionService] Removed custom permissions for membership ${mId}`);
  }

  /**
   * Create an empty permissions record on user registration in PostgreSQL.
   */
  static async createPermissions(userId: string): Promise<void> {
    const uid = String(userId);
    await PermissionRepository.create(uid);
    logger.info(`[PermissionService] Created permissions for user ${uid}`);
  }

  /**
   * Add a membership entry when a Membership is created.
   */
  static async addMembership(userId: string, membership: MembershipParam): Promise<void> {
    const uid = String(userId);
    const mId = String(membership.id || membership.membershipId);

    const entry: MembershipPermissionItem = {
      membershipId: mId,
      organizationId: String(membership.organizationId),
      campusId: String(membership.campusId),
      roleId: String(membership.roleId),
      permissions: membership.permissions ?? '0',
      computed: '0',
    };

    await _updatePermissionsWithRetry(uid, (userPerms) => {
      _recomputeOne(userPerms, entry);
      userPerms.memberships = userPerms.memberships.filter((m) => m.membershipId !== mId);
      userPerms.memberships.push(entry);
    });

    permissionEmitter.emit(PERMISSION_EVENTS.MEMBERSHIP_ADDED, {
      userId: uid,
      membershipId: mId,
      computed: entry.computed,
    });

    logger.info(`[PermissionService] Added membership ${mId} to permissions for user ${uid}`);
  }

  /**
   * Remove a membership entry when a Membership is revoked or deleted.
   */
  static async removeMembership(membershipId: string): Promise<void> {
    const mId = String(membershipId);
    const permRow = await PermissionRepository.findByMembershipId(mId);
    if (!permRow) return;

    const uid = permRow.userId;

    await _updatePermissionsWithRetry(uid, (userPerms) => {
      userPerms.memberships = userPerms.memberships.filter((m) => m.membershipId !== mId);
    });

    await PermissionCache.invalidateUserPermissions(uid);

    permissionEmitter.emit(PERMISSION_EVENTS.MEMBERSHIP_REMOVED, {
      userId: uid,
      membershipId: mId,
    });

    logger.info(`[PermissionService] Removed membership ${mId} from user permissions`);
  }
}

export { serializeGrants };
export default PermissionService;
