import { cacheService } from '../../../../shared/services/cache.service.js';
import { PERIOD_CONSTANTS } from './period.constants.js';
export class PeriodCache {
    static async get(id) {
        return cacheService.get(PERIOD_CONSTANTS.CACHE_NAMESPACE, id);
    }
    static async set(id, period) {
        return cacheService.set(PERIOD_CONSTANTS.CACHE_NAMESPACE, id, period, PERIOD_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidate(id) {
        return cacheService.del(PERIOD_CONSTANTS.CACHE_NAMESPACE, id);
    }
}
