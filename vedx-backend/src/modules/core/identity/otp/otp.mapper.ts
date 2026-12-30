import type { OtpActionResponseDto, VerifyOtpResponseDto } from './otp.dto.js';
import type { OtpPurpose } from './otp.constants.js';
import { OTP_CONSTANTS } from './otp.constants.js';

export class OtpMapper {
  static toOtpActionResponseDto(
    phone: string,
    purpose: OtpPurpose,
    message: string = 'OTP sent successfully',
    retryAfter: number | null = null,
  ): OtpActionResponseDto {
    return {
      message,
      phone,
      purpose,
      resendDurationSeconds: OTP_CONSTANTS.RESEND_COOLDOWN_SECONDS,
      retryAfter,
      expiresInSeconds: OTP_CONSTANTS.DEFAULT_TTL_SECONDS,
      timestamp: new Date().toISOString(),
    };
  }

  static toVerifyOtpResponseDto(
    phone: string,
    purpose: OtpPurpose,
    challengeToken: string,
  ): VerifyOtpResponseDto {
    return {
      verified: true,
      phone,
      purpose,
      challengeToken,
      timestamp: new Date().toISOString(),
    };
  }
}
