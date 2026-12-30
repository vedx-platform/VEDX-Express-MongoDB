import { cacheService } from '../../../../shared/services/cache.service.js';
import { PERMISSION_CONSTANTS } from './permission.constants.js';
export class PermissionCache {
    static async getRole(roleId) {
        return cacheService.get(PERMISSION_CONSTANTS.CACHE_NAMESPACE, roleId);
    }
    static async setRole(roleId, bitmask) {
        return cacheService.set(PERMISSION_CONSTANTS.CACHE_NAMESPACE, roleId, bitmask, PERMISSION_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidateRole(roleId) {
        return cacheService.del(PERMISSION_CONSTANTS.CACHE_NAMESPACE, roleId);
    }
    static async getUserPermissions(userId) {
        return cacheService.get(PERMISSION_CONSTANTS.USER_CACHE_NAMESPACE, userId);
    }
    static async setUserPermissions(userId, permissions) {
        return cacheService.set(PERMISSION_CONSTANTS.USER_CACHE_NAMESPACE, userId, permissions, PERMISSION_CONSTANTS.USER_CACHE_TTL_SECONDS);
    }
    static async invalidateUserPermissions(userId) {
        return cacheService.del(PERMISSION_CONSTANTS.USER_CACHE_NAMESPACE, userId);
    }
}
export default PermissionCache;
