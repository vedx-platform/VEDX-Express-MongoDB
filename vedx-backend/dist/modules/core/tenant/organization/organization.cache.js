import { cacheService } from '../../../../shared/services/cache.service.js';
import { ORGANIZATION_CONSTANTS } from './organization.constants.js';
export class OrganizationCache {
    static async get(id) {
        return cacheService.get(ORGANIZATION_CONSTANTS.CACHE_NAMESPACE, id);
    }
    static async set(id, org) {
        return cacheService.set(ORGANIZATION_CONSTANTS.CACHE_NAMESPACE, id, org, ORGANIZATION_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidate(id) {
        return cacheService.del(ORGANIZATION_CONSTANTS.CACHE_NAMESPACE, id);
    }
}
