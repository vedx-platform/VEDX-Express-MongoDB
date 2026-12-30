import { cacheService } from '../../../../shared/services/cache.service.js';
import { MEMBERSHIP_CONSTANTS } from './membership.constants.js';
export class MembershipCache {
    static async get(id) {
        return cacheService.get(MEMBERSHIP_CONSTANTS.CACHE_NAMESPACE, id);
    }
    static async set(id, membership) {
        return cacheService.set(MEMBERSHIP_CONSTANTS.CACHE_NAMESPACE, id, membership, MEMBERSHIP_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidate(id) {
        return cacheService.del(MEMBERSHIP_CONSTANTS.CACHE_NAMESPACE, id);
    }
}
