import { cacheService } from '../../../../shared/services/cache.service.js';
import { ROLE_CONSTANTS } from './role.constants.js';
export class RoleCache {
    static async get(id) {
        return cacheService.get(ROLE_CONSTANTS.CACHE_NAMESPACE, id);
    }
    static async set(id, role) {
        return cacheService.set(ROLE_CONSTANTS.CACHE_NAMESPACE, id, role, ROLE_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidate(id) {
        return cacheService.del(ROLE_CONSTANTS.CACHE_NAMESPACE, id);
    }
}
