import { cacheService } from '../../../../shared/services/cache.service.js';
import { FILE_CONSTANTS } from './file.constants.js';
import type { FileRow } from './file.types.js';

export class FileCache {
  static async get(id: string): Promise<FileRow | null> {
    return cacheService.get<FileRow>(FILE_CONSTANTS.CACHE_NAMESPACE, id);
  }

  static async set(id: string, file: FileRow): Promise<boolean> {
    return cacheService.set(
      FILE_CONSTANTS.CACHE_NAMESPACE,
      id,
      file,
      FILE_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidate(id: string): Promise<boolean> {
    return cacheService.del(FILE_CONSTANTS.CACHE_NAMESPACE, id);
  }

  static async invalidateMany(ids: string[]): Promise<number> {
    return cacheService.delMany(FILE_CONSTANTS.CACHE_NAMESPACE, ids);
  }
}
