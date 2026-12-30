import { cacheService } from '../../../../shared/services/cache.service.js';
import { PERMISSION_CONSTANTS } from './permission.constants.js';
import type { UserPermissions } from './permission.types.js';

export class PermissionCache {
  static async getRole(roleId: string): Promise<string | null> {
    return cacheService.get<string>(PERMISSION_CONSTANTS.CACHE_NAMESPACE, roleId);
  }

  static async setRole(roleId: string, bitmask: string): Promise<boolean> {
    return cacheService.set(
      PERMISSION_CONSTANTS.CACHE_NAMESPACE,
      roleId,
      bitmask,
      PERMISSION_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidateRole(roleId: string): Promise<boolean> {
    return cacheService.del(PERMISSION_CONSTANTS.CACHE_NAMESPACE, roleId);
  }

  static async getUserPermissions(userId: string): Promise<UserPermissions | null> {
    return cacheService.get<UserPermissions>(PERMISSION_CONSTANTS.USER_CACHE_NAMESPACE, userId);
  }

  static async setUserPermissions(userId: string, permissions: UserPermissions): Promise<boolean> {
    return cacheService.set(
      PERMISSION_CONSTANTS.USER_CACHE_NAMESPACE,
      userId,
      permissions,
      PERMISSION_CONSTANTS.USER_CACHE_TTL_SECONDS,
    );
  }

  static async invalidateUserPermissions(userId: string): Promise<boolean> {
    return cacheService.del(PERMISSION_CONSTANTS.USER_CACHE_NAMESPACE, userId);
  }
}

export default PermissionCache;
