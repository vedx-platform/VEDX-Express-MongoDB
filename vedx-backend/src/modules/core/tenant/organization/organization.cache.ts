import { cacheService } from '../../../../shared/services/cache.service.js';
import { ORGANIZATION_CONSTANTS } from './organization.constants.js';
import type { OrganizationResponseDto } from './organization.dto.js';

export class OrganizationCache {
  static async get(id: string): Promise<OrganizationResponseDto | null> {
    return cacheService.get<OrganizationResponseDto>(ORGANIZATION_CONSTANTS.CACHE_NAMESPACE, id);
  }

  static async set(id: string, org: OrganizationResponseDto): Promise<boolean> {
    return cacheService.set(
      ORGANIZATION_CONSTANTS.CACHE_NAMESPACE,
      id,
      org,
      ORGANIZATION_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidate(id: string): Promise<boolean> {
    return cacheService.del(ORGANIZATION_CONSTANTS.CACHE_NAMESPACE, id);
  }
}
