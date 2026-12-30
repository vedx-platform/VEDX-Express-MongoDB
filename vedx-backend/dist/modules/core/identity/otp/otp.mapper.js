import { OTP_CONSTANTS } from './otp.constants.js';
export class OtpMapper {
    static toOtpActionResponseDto(phone, purpose, message = 'OTP sent successfully', retryAfter = null) {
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
    static toVerifyOtpResponseDto(phone, purpose, challengeToken) {
        return {
            verified: true,
            phone,
            purpose,
            challengeToken,
            timestamp: new Date().toISOString(),
        };
    }
}
