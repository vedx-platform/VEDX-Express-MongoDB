import { cacheService } from '../../../../shared/services/cache.service.js';
import { MEMBERSHIP_CONSTANTS } from './membership.constants.js';
import type { MembershipResponseDto } from './membership.dto.js';

export class MembershipCache {
  static async get(id: string): Promise<MembershipResponseDto | null> {
    return cacheService.get<MembershipResponseDto>(MEMBERSHIP_CONSTANTS.CACHE_NAMESPACE, id);
  }

  static async set(id: string, membership: MembershipResponseDto): Promise<boolean> {
    return cacheService.set(
      MEMBERSHIP_CONSTANTS.CACHE_NAMESPACE,
      id,
      membership,
      MEMBERSHIP_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidate(id: string): Promise<boolean> {
    return cacheService.del(MEMBERSHIP_CONSTANTS.CACHE_NAMESPACE, id);
  }
}
