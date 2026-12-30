import bcrypt from 'bcrypt';
import crypto from 'crypto';
import { UserRepository } from '../user/index.js';
import { UserMapper } from '../user/user.mapper.js';
import { SessionService } from '../session/index.js';
import { MembershipRepository } from '../../tenant/membership/index.js';
import { PermissionService } from '../permission/index.js';
import { AuthMapper } from './auth.mapper.js';
import { AUTH_CONSTANTS } from './auth.constants.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { OtpService, OtpPurpose } from '../otp/index.js';
import { UserStatus } from '../user/user.constants.js';
import { MembershipStatus } from '../../tenant/membership/membership.constants.js';

import type {
  CompleteRegistrationInput,
  GetLoginAccountsInput,
  LoginPasswordInput,
  SwitchMembershipInput,
  ChangePasswordInput,
  ResetPasswordInput,
} from './auth.types.js';

import type {
  VerifyRegistrationResponseDto,
  VerifyLoginOtpResponseDto,
  LoginResponseDto,
  SwitchMembershipResponseDto,
  AuthActionResultDto,
} from './auth.dto.js';

export class AuthService {
  private static hashAadhaar(aadhaar: string): string {
    return crypto.createHash('sha256').update(aadhaar).digest('hex');
  }

  /* =========================================================
     REGISTRATION (CHALLENGE TOKEN CONSUMPTION)
  ========================================================= */

  static async completeRegistration(
    input: CompleteRegistrationInput,
  ): Promise<VerifyRegistrationResponseDto> {
    const { challengeToken, aadhaar, name, password, gender, dob } = input;

    // Atomically consume challenge token bound to REGISTER purpose.
    // Extracts verified phone number stored in challenge payload. Never trust unverified client phone!
    const challengePayload = await OtpService.verifyAndConsumeChallengeToken(
      challengeToken,
      undefined,
      OtpPurpose.REGISTER,
    );

    const verifiedPhone = challengePayload.phone;
    const aadhaarHash = this.hashAadhaar(aadhaar);

    const existingUser = await UserRepository.findByAadhaarHash(aadhaarHash);
    if (existingUser) {
      throw new AppError('Aadhaar already registered', STATUS_CODES.CONFLICT);
    }

    const existingPhoneUser = await UserRepository.findByPhone(verifiedPhone);
    if (existingPhoneUser) {
      throw new AppError('Phone number already registered', STATUS_CODES.CONFLICT);
    }

    const passwordHash = await bcrypt.hash(password, AUTH_CONSTANTS.SALT_ROUNDS);

    const baseUsername =
      name
        .toLowerCase()
        .replace(/[^a-z0-9]/g, '')
        .slice(0, 20) || 'user';
    let user: any = null;
    const MAX_ATTEMPTS = 5;

    for (let attempt = 0; attempt < MAX_ATTEMPTS; attempt++) {
      const candidateUsername =
        attempt === MAX_ATTEMPTS - 1
          ? `${baseUsername}${crypto.randomBytes(4).toString('hex')}`
          : `${baseUsername}${crypto.randomInt(10000, 99999)}`;

      const existing = await UserRepository.findByUsername(candidateUsername);
      if (existing) continue;

      try {
        user = await UserRepository.createWithProfile({
          name,
          username: candidateUsername,
          aadhaarHash,
          phone: verifiedPhone,
          passwordHash,
          dob: typeof dob === 'string' ? dob : new Date(dob).toISOString().split('T')[0],
          gender: String(gender) as any,
          isAdmin: false,
          status: UserStatus.ACTIVE,
          isVerified: true,
        });
        break;
      } catch (err: any) {
        if (
          err?.code === '23505' &&
          (err?.constraint?.includes('username') || err?.detail?.includes('username'))
        ) {
          continue;
        }
        throw err;
      }
    }

    if (!user) {
      throw new AppError(
        'Failed to generate a unique username, please try again',
        STATUS_CODES.CONFLICT,
      );
    }

    return { userId: user.id, username: user.username };
  }

  /* =========================================================
     LOGIN (CHALLENGE TOKEN & PASSWORD VERIFICATION)
  ========================================================= */

  static async getLoginAccounts(input: GetLoginAccountsInput): Promise<VerifyLoginOtpResponseDto> {
    const { challengeToken } = input;

    // Inspect challenge token bound to LOGIN purpose. Extracts verified phone number bound to challenge.
    const challengePayload = await OtpService.peekChallengeToken(challengeToken, OtpPurpose.LOGIN);

    const verifiedPhone = challengePayload.phone;
    const user = await UserRepository.findByPhone(verifiedPhone);
    if (!user || user.status !== UserStatus.ACTIVE) {
      throw new AppError('User not found or inactive', STATUS_CODES.NOT_FOUND);
    }

    return {
      accounts: [UserMapper.toUserMiniDto(user)],
    };
  }

  static async loginWithPassword(input: LoginPasswordInput): Promise<LoginResponseDto> {
    const { username, password, challengeToken, ip, userAgent, deviceId, deviceName } = input;

    const user = await UserRepository.findByIdentifier(username);
    if (!user || user.status !== UserStatus.ACTIVE) {
      throw new AppError('Invalid credentials', STATUS_CODES.UNAUTHORIZED);
    }

    // If challenge token was provided, verify and atomically consume it bound to LOGIN purpose and user phone.
    if (challengeToken) {
      await OtpService.verifyAndConsumeChallengeToken(challengeToken, user.phone, OtpPurpose.LOGIN);
    }

    const isMatch = await bcrypt.compare(password, user.passwordHash);
    if (!isMatch) {
      throw new AppError('Invalid credentials', STATUS_CODES.UNAUTHORIZED);
    }

    const userMemberships = await MembershipRepository.findByUserId(user.id);
    const activeMemberships = userMemberships.filter(
      (m: any) => m.status === MembershipStatus.ACTIVE,
    );
    const defaultMembership = activeMemberships.length > 0 ? activeMemberships[0] : null;

    let membershipId: string | null = null;
    let organizationId: string | null = null;
    let campusId: string | null = null;
    let roleId: string | null = null;
    let permissions = '0';

    if (defaultMembership) {
      membershipId = defaultMembership.id;
      organizationId = defaultMembership.organizationId;
      campusId = defaultMembership.campusId;
      roleId = defaultMembership.roleId;

      permissions = await PermissionService.getEffectivePermissions(user.id, defaultMembership.id);
    } else {
      permissions = await PermissionService.getEffectivePermissions(user.id);
    }

    const { token } = await SessionService.createStatefulSession({
      userId: user.id,
      isAdmin: user.isAdmin,
      membershipId,
      organizationId,
      campusId,
      roleId,
      deviceId: deviceId || 'unknown',
      deviceName: deviceName || 'browser',
      ipAddress: ip,
      userAgent,
      permissions,
    });

    return AuthMapper.toLoginResponseDto({
      user: UserMapper.toUserMiniDto(user),
      token,
      membershipId,
      organizationId,
      campusId,
      roleId,
      permissions,
    });
  }

  /* =========================================================
     MEMBERSHIP SWITCHING & PASSWORD MANAGEMENT
  ========================================================= */

  static async switchMembership(
    input: SwitchMembershipInput,
  ): Promise<SwitchMembershipResponseDto> {
    const { userId, sessionId, membershipId } = input;

    if (!sessionId) {
      throw new AppError('Session ID is required to switch membership', STATUS_CODES.BAD_REQUEST);
    }

    const membership = await MembershipRepository.findById(membershipId);
    if (!membership) throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);

    if (membership.userId !== userId) {
      throw new AppError(
        'Access denied: membership does not belong to this user',
        STATUS_CODES.FORBIDDEN,
      );
    }

    if (membership.status !== MembershipStatus.ACTIVE) {
      throw new AppError('Access denied: membership is not active', STATUS_CODES.FORBIDDEN);
    }

    const permissions = await PermissionService.getEffectivePermissions(userId, membership.id);

    await SessionService.switchMembershipContext(sessionId, {
      membershipId: membership.id,
      organizationId: membership.organizationId,
      campusId: membership.campusId,
      roleId: membership.roleId,
      permissions,
    });

    return AuthMapper.toSwitchMembershipResponseDto({
      membershipId: membership.id,
      organizationId: membership.organizationId,
      campusId: membership.campusId,
      roleId: membership.roleId,
    });
  }

  static async changePassword(input: ChangePasswordInput): Promise<AuthActionResultDto> {
    const { userId, oldPassword, newPassword } = input;
    const user = await UserRepository.findById(userId);
    if (!user) throw new AppError('User not found', STATUS_CODES.NOT_FOUND);

    const isMatch = await bcrypt.compare(oldPassword, user.passwordHash);
    if (!isMatch) throw new AppError('Incorrect password', STATUS_CODES.UNAUTHORIZED);

    const passwordHash = await bcrypt.hash(newPassword, AUTH_CONSTANTS.SALT_ROUNDS);
    await UserRepository.update(userId, { passwordHash });

    return { success: true, message: 'Password changed successfully' };
  }

  static async resetPassword(input: ResetPasswordInput): Promise<AuthActionResultDto> {
    const { challengeToken, newPassword, aadhaar } = input;

    // Atomically consume challenge token bound to FORGOT_PASSWORD purpose.
    const payload = await OtpService.verifyAndConsumeChallengeToken(
      challengeToken,
      undefined,
      OtpPurpose.FORGOT_PASSWORD,
    );

    const verifiedPhone = payload.phone;
    let user = await UserRepository.findByPhone(verifiedPhone);

    if (!user && aadhaar) {
      const aadhaarHash = this.hashAadhaar(aadhaar);
      user = await UserRepository.findByAadhaarHash(aadhaarHash);
    }

    if (!user) throw new AppError('User not found', STATUS_CODES.NOT_FOUND);

    const passwordHash = await bcrypt.hash(newPassword, AUTH_CONSTANTS.SALT_ROUNDS);
    await UserRepository.update(user.id, { passwordHash });

    await SessionService.logoutAllUserSessions(user.id);

    return { success: true, message: 'Password reset successfully' };
  }
}
