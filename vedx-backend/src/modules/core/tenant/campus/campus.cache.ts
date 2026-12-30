import { cacheService } from '../../../../shared/services/cache.service.js';
import { CAMPUS_CONSTANTS } from './campus.constants.js';
import type { CampusResponseDto } from './campus.dto.js';

export class CampusCache {
  static async get(id: string): Promise<CampusResponseDto | null> {
    return cacheService.get<CampusResponseDto>(CAMPUS_CONSTANTS.CACHE_NAMESPACE, id);
  }

  static async set(id: string, campus: CampusResponseDto): Promise<boolean> {
    return cacheService.set(
      CAMPUS_CONSTANTS.CACHE_NAMESPACE,
      id,
      campus,
      CAMPUS_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidate(id: string): Promise<boolean> {
    return cacheService.del(CAMPUS_CONSTANTS.CACHE_NAMESPACE, id);
  }
}
