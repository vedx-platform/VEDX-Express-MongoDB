import { cacheService } from '../../../../shared/services/cache.service.js';
import { USER_CONSTANTS } from './user.constants.js';
import type { UserResponseDto, UserFullResponseDto } from './user.dto.js';

export class UserCache {
  static async getUser(userId: string): Promise<UserResponseDto | null> {
    return cacheService.get<UserResponseDto>(USER_CONSTANTS.CACHE_NAMESPACE, userId);
  }

  static async setUser(userId: string, user: UserResponseDto): Promise<boolean> {
    return cacheService.set(
      USER_CONSTANTS.CACHE_NAMESPACE,
      userId,
      user,
      USER_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async getFullProfile(userId: string): Promise<UserFullResponseDto | null> {
    return cacheService.get<UserFullResponseDto>(USER_CONSTANTS.CACHE_NAMESPACE, `full:${userId}`);
  }

  static async setFullProfile(userId: string, profile: UserFullResponseDto): Promise<boolean> {
    return cacheService.set(
      USER_CONSTANTS.CACHE_NAMESPACE,
      `full:${userId}`,
      profile,
      USER_CONSTANTS.CACHE_TTL_SECONDS,
    );
  }

  static async invalidateUser(userId: string): Promise<number> {
    return cacheService.delMany(USER_CONSTANTS.CACHE_NAMESPACE, [userId, `full:${userId}`]);
  }
}
