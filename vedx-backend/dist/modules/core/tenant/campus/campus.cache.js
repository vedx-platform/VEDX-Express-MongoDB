import { cacheService } from '../../../../shared/services/cache.service.js';
import { CAMPUS_CONSTANTS } from './campus.constants.js';
export class CampusCache {
    static async get(id) {
        return cacheService.get(CAMPUS_CONSTANTS.CACHE_NAMESPACE, id);
    }
    static async set(id, campus) {
        return cacheService.set(CAMPUS_CONSTANTS.CACHE_NAMESPACE, id, campus, CAMPUS_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidate(id) {
        return cacheService.del(CAMPUS_CONSTANTS.CACHE_NAMESPACE, id);
    }
}
