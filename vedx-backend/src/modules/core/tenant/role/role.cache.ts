import { cacheService } from '../../../../shared/services/cache.service.js';
import { ROLE_CONSTANTS } from './role.constants.js';
import type { RoleResponseDto } from './role.dto.js';

export class RoleCache {
  static async get(id: string): Promise<RoleResponseDto | null> {
    return cacheService.get<RoleResponseDto>(ROLE_CONSTANTS.CACHE_NAMESPACE, id);
  }

  static async set(id: string, role: RoleResponseDto): Promise<boolean> {
    return cacheService.set(
      ROLE_CONSTANTS.CACHE_NAMESPACE,
      id,
      role,
      ROLE_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidate(id: string): Promise<boolean> {
    return cacheService.del(ROLE_CONSTANTS.CACHE_NAMESPACE, id);
  }
}
