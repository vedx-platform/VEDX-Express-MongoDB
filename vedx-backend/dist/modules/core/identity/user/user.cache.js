import { cacheService } from '../../../../shared/services/cache.service.js';
import { USER_CONSTANTS } from './user.constants.js';
export class UserCache {
    static async getUser(userId) {
        return cacheService.get(USER_CONSTANTS.CACHE_NAMESPACE, userId);
    }
    static async setUser(userId, user) {
        return cacheService.set(USER_CONSTANTS.CACHE_NAMESPACE, userId, user, USER_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async getFullProfile(userId) {
        return cacheService.get(USER_CONSTANTS.CACHE_NAMESPACE, `full:${userId}`);
    }
    static async setFullProfile(userId, profile) {
        return cacheService.set(USER_CONSTANTS.CACHE_NAMESPACE, `full:${userId}`, profile, USER_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidateUser(userId) {
        return cacheService.delMany(USER_CONSTANTS.CACHE_NAMESPACE, [userId, `full:${userId}`]);
    }
}
