import crypto from 'crypto';
import { UserRepository } from './user.repository.js';
import { UserMapper } from './user.mapper.js';
import { UserCache } from './user.cache.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { OtpService, OtpPurpose } from '../otp/index.js';
import { logger } from '../../../../shared/observability/index.js';
import { UserStatus, Gender } from './user.constants.js';
import type {
  UserResponseDto,
  UserFullResponseDto,
  UpdateUserRequestDto,
  UpdateUserPrivacyDto,
  UserMiniResponseDto,
  UserQueryDto,
  UserMiniQueryDto,
  UserPaginatedResponseDto,
  UserActionResultDto,
  BlockUserRequestDto,
  SuspendUserRequestDto,
  ChangeEmailRequestDto,
  ChangePhoneRequestDto,
  ChangeAadhaarRequestDto,
} from './user.dto.js';

export class UserService {
  static async getById(userId: string): Promise<UserResponseDto> {
    const cached = await UserCache.getUser(userId);
    if (cached) return cached;

    const user = await UserRepository.findById(userId);
    if (!user) {
      throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
    }

    const dto = UserMapper.toUserDto(user);
    await UserCache.setUser(userId, dto);
    return dto;
  }

  static async getFullProfile(userId: string): Promise<UserFullResponseDto> {
    const cached = await UserCache.getFullProfile(userId);
    if (cached) return cached;

    const fullProfile = await UserRepository.findFullProfile(userId);
    if (!fullProfile) {
      throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
    }

    const fullDto = UserMapper.toUserFullDto(fullProfile);
    await UserCache.setFullProfile(userId, fullDto);
    return fullDto;
  }

  static async invalidateUser(userId: string): Promise<void> {
    await UserCache.invalidateUser(userId);
  }

  static async updateUser(userId: string, input: UpdateUserRequestDto): Promise<UserResponseDto> {
    const user = await UserRepository.findById(userId);
    if (!user) {
      throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
    }

    const updatedUser = await UserRepository.update(userId, {
      name: input.name,
      gender: input.gender,
      isPrivate: input.isPrivate,
    });

    if (!updatedUser) {
      throw new AppError('Failed to update user', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }

    if (input.bio !== undefined || input.skills !== undefined) {
      await UserRepository.upsertProfile(userId, {
        bio: input.bio,
        skills: input.skills,
      });
    }

    await this.invalidateUser(userId);
    return UserMapper.toUserDto(updatedUser);
  }

  static async updatePrivacy(input: UpdateUserPrivacyDto): Promise<UserResponseDto> {
    return this.updateUser(input.userId, { isPrivate: input.isPrivate });
  }

  static async listUsers(options: UserQueryDto): Promise<UserPaginatedResponseDto> {
    const isVerified =
      typeof options.isVerified === 'string' ? options.isVerified === 'true' : options.isVerified;
    const isPrivate =
      typeof options.isPrivate === 'string' ? options.isPrivate === 'true' : options.isPrivate;
    const { data, nextCursor } = await UserRepository.findPaginated({
      ...options,
      isVerified,
      isPrivate,
    });
    return {
      data: data.map(UserMapper.toUserDto),
      nextCursor,
    };
  }

  static async listMini(query: UserMiniQueryDto = {}): Promise<UserMiniResponseDto[]> {
    const isVerified =
      typeof query.isVerified === 'string' ? query.isVerified === 'true' : query.isVerified;
    const { data } = await UserRepository.findPaginated({
      limit: query.limit ? Number(query.limit) : 50,
      search: query.search,
      status: query.status || UserStatus.ACTIVE,
      isVerified,
    });
    return data.map(UserMapper.toUserMiniDto);
  }

  static async getMiniById(
    idOrIds: string | string[],
  ): Promise<UserMiniResponseDto | Record<string, UserMiniResponseDto> | null> {
    if (Array.isArray(idOrIds)) {
      const result: Record<string, UserMiniResponseDto> = {};
      const users = await UserRepository.findByIds(idOrIds);
      for (const u of users) {
        result[u.id] = UserMapper.toUserMiniDto(u);
      }
      return result;
    } else {
      const u = await UserRepository.findById(idOrIds);
      if (!u) return null;
      return UserMapper.toUserMiniDto(u);
    }
  }

  static async deleteUser(userId: string): Promise<UserActionResultDto> {
    await UserRepository.softDelete(userId);
    await this.invalidateUser(userId);
    return { success: true, message: 'User deleted successfully' };
  }

  static async restore(userId: string): Promise<UserActionResultDto> {
    await UserRepository.update(userId, { deletedAt: null as any, status: UserStatus.ACTIVE });
    await this.invalidateUser(userId);
    return { success: true, message: 'User restored successfully' };
  }

  static async block(input: BlockUserRequestDto): Promise<UserActionResultDto> {
    const { userId, reason } = input;
    await UserRepository.update(userId, { status: UserStatus.BLOCKED, statusReason: reason });
    await this.invalidateUser(userId);
    return { success: true, message: 'User blocked successfully' };
  }

  static async unblock(userId: string): Promise<UserActionResultDto> {
    await UserRepository.update(userId, { status: UserStatus.ACTIVE, statusReason: null });
    await this.invalidateUser(userId);
    return { success: true, message: 'User unblocked successfully' };
  }

  static async suspend(input: SuspendUserRequestDto): Promise<UserActionResultDto> {
    const { userId, reason } = input;
    await UserRepository.update(userId, { status: UserStatus.SUSPENDED, statusReason: reason });
    await this.invalidateUser(userId);
    return { success: true, message: 'User suspended successfully' };
  }

  static async activate(userId: string): Promise<UserActionResultDto> {
    await UserRepository.update(userId, { status: UserStatus.ACTIVE, statusReason: null });
    await this.invalidateUser(userId);
    return { success: true, message: 'User activated successfully' };
  }

  /* =========================================================
     SENSITIVE ACCOUNT DETAILS UPDATE FLOWS (DIRECT OTP CHALLENGE)
  ========================================================= */

  static async changeEmail(
    input: ChangeEmailRequestDto,
  ): Promise<{ success: boolean; newEmail: string }> {
    const { userId, newEmail, challengeToken } = input;

    const user = await UserRepository.findById(userId);
    if (!user) {
      throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
    }

    const existing = await UserRepository.findByEmail(newEmail.toLowerCase());
    if (existing && existing.id !== userId) {
      throw new AppError('Email is already in use', STATUS_CODES.CONFLICT);
    }

    await OtpService.verifyAndConsumeChallengeToken(
      challengeToken,
      user.phone,
      OtpPurpose.CHANGE_EMAIL,
    );

    await UserRepository.update(userId, { email: newEmail.toLowerCase() });
    await this.invalidateUser(userId);

    return { success: true, newEmail: newEmail.toLowerCase() };
  }

  static async changePhone(
    input: ChangePhoneRequestDto,
  ): Promise<{ success: boolean; newPhone: string }> {
    const { userId, newPhone, challengeToken } = input;

    const user = await UserRepository.findById(userId);
    if (!user) {
      throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
    }

    const existing = await UserRepository.findByPhone(newPhone);
    if (existing && existing.id !== userId) {
      throw new AppError('Phone number is already in use', STATUS_CODES.CONFLICT);
    }

    await OtpService.verifyAndConsumeChallengeToken(
      challengeToken,
      newPhone,
      OtpPurpose.CHANGE_PHONE,
    );

    await UserRepository.update(userId, { phone: newPhone });
    await this.invalidateUser(userId);

    return { success: true, newPhone };
  }

  static async changeAadhaar(input: ChangeAadhaarRequestDto): Promise<UserActionResultDto> {
    const { userId, newAadhaar, challengeToken } = input;

    const user = await UserRepository.findById(userId);
    if (!user) {
      throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
    }

    const newAadhaarHash = crypto.createHash('sha256').update(newAadhaar).digest('hex');
    const existing = await UserRepository.findByAadhaarHash(newAadhaarHash);
    if (existing && existing.id !== userId) {
      throw new AppError('Aadhaar number is already registered', STATUS_CODES.CONFLICT);
    }

    await OtpService.verifyAndConsumeChallengeToken(
      challengeToken,
      user.phone,
      OtpPurpose.CHANGE_AADHAAR,
    );

    await UserRepository.update(userId, { aadhaarHash: newAadhaarHash });
    await this.invalidateUser(userId);

    return { success: true };
  }

  static async autoUnsuspendExpired(): Promise<void> {
    logger.info('⏳ Starting automatic unsuspension scan...');
    try {
      const expiredUsers = await UserRepository.findExpiredSuspendedUsers();
      if (expiredUsers.length > 0) {
        logger.info(`Found ${expiredUsers.length} users with expired suspensions to unsuspend.`);
        for (const user of expiredUsers) {
          await UserRepository.update(user.id, {
            status: UserStatus.ACTIVE,
            suspendedUntil: null,
            statusReason: null,
          });
          await this.invalidateUser(user.id);
          logger.info(`Successfully unsuspended user: ${user.id} (${user.username})`);
        }
      }
    } catch (error) {
      logger.error({ err: error }, '❌ Error during automatic user unsuspension job');
    }
  }
}
