import crypto from 'crypto';
import { OtpCache } from './otp.cache.js';
import { OtpRepository } from './otp.repository.js';
import { OtpMapper } from './otp.mapper.js';
import { OTP_CONSTANTS, OtpStatus } from './otp.constants.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { logger } from '../../../../shared/observability/index.js';
import config from '../../../../config/index.js';

import type {
  SendOtpRequestDto,
  VerifyOtpRequestDto,
  ResendOtpRequestDto,
  OtpActionResponseDto,
  VerifyOtpResponseDto,
} from './otp.dto.js';

import type { CanResendCheck, OtpState, ChallengeTokenPayload } from './otp.types.js';

export class OtpService {
  private static hashOtp(otp: string): string {
    return crypto.createHash('sha256').update(otp).digest('hex');
  }

  private static hashToken(token: string): string {
    return crypto.createHash('sha256').update(token).digest('hex');
  }

  private static generateOtpCode(): string {
    if (config.nodeEnv !== 'production' && config.testOtp) {
      return config.testOtp;
    }
    return crypto.randomInt(100000, 999999).toString();
  }

  private static generateChallengeToken(): string {
    return crypto.randomBytes(32).toString('hex');
  }

  private static async sendSms(phone: string, otp: string, purpose: string): Promise<void> {
    logger.info(`📲 SMS [${purpose.toUpperCase()}]: Sending OTP ${otp} to phone ${phone}`);
    // Provider SMS integration point
  }

  static async canResend(phone: string, purpose: string): Promise<CanResendCheck> {
    const remaining = await OtpCache.getRemainingCooldown(phone, purpose);
    if (remaining > 0) {
      return { canResend: false, retryAfter: remaining };
    }
    return { canResend: true, retryAfter: 0 };
  }

  static async sendOTP(input: SendOtpRequestDto): Promise<OtpActionResponseDto> {
    const { phone, purpose } = input;

    const resendCheck = await this.canResend(phone, purpose);
    if (!resendCheck.canResend) {
      throw new AppError(
        `Please wait ${resendCheck.retryAfter} seconds before requesting a new OTP`,
        STATUS_CODES.TOO_MANY_REQUESTS,
      );
    }

    const otpCode = this.generateOtpCode();
    const otpHash = this.hashOtp(otpCode);
    const now = new Date();
    const expiresAt = new Date(now.getTime() + OTP_CONSTANTS.DEFAULT_TTL_SECONDS * 1000);

    const state: OtpState = {
      phone,
      purpose,
      otpHash,
      attempts: 0,
      createdAt: now.toISOString(),
      expiresAt: expiresAt.toISOString(),
    };

    await OtpCache.set(phone, purpose, state);

    await OtpRepository.logOtp({
      phone,
      purpose,
      status: OtpStatus.PENDING,
      attempts: 0,
      expiresAt,
    });

    await this.sendSms(phone, otpCode, purpose);

    return OtpMapper.toOtpActionResponseDto(phone, purpose, 'OTP sent successfully');
  }

  static async resendOTP(input: ResendOtpRequestDto): Promise<OtpActionResponseDto> {
    const { phone, purpose } = input;
    const existingState = await OtpCache.get(phone, purpose);

    if (!existingState) {
      throw new AppError(
        'No pending OTP request found. Please initiate a new OTP request.',
        STATUS_CODES.BAD_REQUEST,
      );
    }

    return this.sendOTP({ phone, purpose });
  }

  static async verifyOTP(input: VerifyOtpRequestDto): Promise<VerifyOtpResponseDto> {
    const { phone, purpose, otp } = input;
    const state = await OtpCache.get(phone, purpose);

    if (!state) {
      throw new AppError(
        'OTP expired or invalid. Please request a new OTP.',
        STATUS_CODES.BAD_REQUEST,
      );
    }

    if (state.attempts >= OTP_CONSTANTS.MAX_VERIFICATION_ATTEMPTS) {
      await OtpCache.delete(phone, purpose);
      throw new AppError(
        'Maximum OTP verification attempts exceeded. Please request a new OTP.',
        STATUS_CODES.TOO_MANY_REQUESTS,
      );
    }

    const inputHash = this.hashOtp(otp);
    if (inputHash !== state.otpHash) {
      state.attempts += 1;
      await OtpCache.update(phone, purpose, state);

      const remainingAttempts = OTP_CONSTANTS.MAX_VERIFICATION_ATTEMPTS - state.attempts;
      if (remainingAttempts <= 0) {
        await OtpCache.delete(phone, purpose);
        throw new AppError(
          'Invalid OTP. Maximum attempts exceeded.',
          STATUS_CODES.TOO_MANY_REQUESTS,
        );
      }

      throw new AppError(
        `Invalid OTP. You have ${remainingAttempts} attempt(s) remaining.`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    // Invalidate the verified OTP state from Redis
    await OtpCache.delete(phone, purpose);

    // Audit log update
    const latestLog = await OtpRepository.findLatest(phone, purpose);
    if (latestLog) {
      await OtpRepository.updateStatus(
        latestLog.id,
        OtpStatus.VERIFIED,
        new Date(),
        state.attempts + 1,
      );
    }

    // Issue cryptographically secure short-lived single-use challenge token
    const challengeToken = this.generateChallengeToken();
    const tokenHash = this.hashToken(challengeToken);
    const now = new Date();
    const expiresAt = new Date(now.getTime() + OTP_CONSTANTS.CHALLENGE_TOKEN_TTL_SECONDS * 1000);

    const challengePayload: ChallengeTokenPayload = {
      phone,
      purpose,
      issuedAt: now.toISOString(),
      expiresAt: expiresAt.toISOString(),
    };

    await OtpCache.setChallenge(tokenHash, challengePayload);

    return OtpMapper.toVerifyOtpResponseDto(phone, purpose, challengeToken);
  }

  /* =========================================================
     INTERNAL CHALLENGE TOKEN VERIFICATION & CONSUMPTION
  ========================================================= */

  static async peekChallengeToken(
    challengeToken: string,
    purpose?: string,
  ): Promise<ChallengeTokenPayload> {
    if (!challengeToken) {
      throw new AppError('Challenge token is required', STATUS_CODES.UNAUTHORIZED);
    }

    const tokenHash = this.hashToken(challengeToken);
    const payload = await OtpCache.getChallenge(tokenHash);

    if (!payload) {
      throw new AppError(
        'Challenge token invalid, expired, or already used',
        STATUS_CODES.UNAUTHORIZED,
      );
    }

    if (purpose && payload.purpose !== purpose) {
      throw new AppError('Challenge token mismatch for purpose', STATUS_CODES.UNAUTHORIZED);
    }

    return payload;
  }

  static async verifyAndConsumeChallengeToken(
    challengeToken: string,
    phone?: string,
    purpose?: string,
  ): Promise<ChallengeTokenPayload> {
    const payload = await this.peekChallengeToken(challengeToken, purpose);

    if (phone && payload.phone !== phone) {
      throw new AppError('Challenge token mismatch for phone number', STATUS_CODES.UNAUTHORIZED);
    }

    const tokenHash = this.hashToken(challengeToken);
    // Atomic single-use consumption: revoke immediately
    await OtpCache.deleteChallenge(tokenHash);

    return payload;
  }
}
