import { cacheService } from '../../../../shared/services/cache.service.js';
import { PERIOD_CONSTANTS } from './period.constants.js';
import type { AcademicPeriodResponseDto } from './period.dto.js';

export class PeriodCache {
  static async get(id: string): Promise<AcademicPeriodResponseDto | null> {
    return cacheService.get<AcademicPeriodResponseDto>(PERIOD_CONSTANTS.CACHE_NAMESPACE, id);
  }

  static async set(id: string, period: AcademicPeriodResponseDto): Promise<boolean> {
    return cacheService.set(
      PERIOD_CONSTANTS.CACHE_NAMESPACE,
      id,
      period,
      PERIOD_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidate(id: string): Promise<boolean> {
    return cacheService.del(PERIOD_CONSTANTS.CACHE_NAMESPACE, id);
  }
}
