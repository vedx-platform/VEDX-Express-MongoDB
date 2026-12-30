import { cacheService } from '../../../../shared/services/cache.service.js';
import { FILE_CONSTANTS } from './file.constants.js';
export class FileCache {
    static async get(id) {
        return cacheService.get(FILE_CONSTANTS.CACHE_NAMESPACE, id);
    }
    static async set(id, file) {
        return cacheService.set(FILE_CONSTANTS.CACHE_NAMESPACE, id, file, FILE_CONSTANTS.CACHE_TTL_SECONDS);
    }
    static async invalidate(id) {
        return cacheService.del(FILE_CONSTANTS.CACHE_NAMESPACE, id);
    }
    static async invalidateMany(ids) {
        return cacheService.delMany(FILE_CONSTANTS.CACHE_NAMESPACE, ids);
    }
}
