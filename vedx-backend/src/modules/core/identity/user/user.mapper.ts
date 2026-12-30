import type { UserRow, FullUserProfile } from './user.types.js';
import type { UserResponseDto, UserFullResponseDto, UserMiniResponseDto } from './user.dto.js';
import { Gender, UserStatus } from './user.constants.js';

export class UserMapper {
  static toUserDto(user: UserRow): UserResponseDto {
    return {
      id: user.id,
      name: user.name,
      username: user.username,
      phone: user.phone,
      email: user.email,
      gender: user.gender as Gender,
      dob: user.dob,
      isVerified: user.isVerified,
      status: user.status as UserStatus,
      isAdmin: user.isAdmin,
      createdAt: user.createdAt.toISOString(),
    };
  }

  static toUserMiniDto(user: UserRow): UserMiniResponseDto {
    return {
      id: user.id,
      name: user.name,
      username: user.username,
      status: (user.status as UserStatus) || UserStatus.ACTIVE,
      isVerified: user.isVerified ?? false,
      avatarUrl: null,
    };
  }

  static toUserFullDto(fullProfile: FullUserProfile): UserFullResponseDto {
    const { user, profile } = fullProfile;
    return {
      ...UserMapper.toUserDto(user),
      bio: profile?.bio ?? null,
      skills: profile?.skills ?? [],
    };
  }
}
