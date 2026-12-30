export { OtpPurpose, OtpStatus } from './otp.enums.js';
export const OTP_CONSTANTS = {
    CACHE_NAMESPACE: 'otp',
    COOLDOWN_CACHE_NAMESPACE: 'otp_cooldown',
    CHALLENGE_CACHE_NAMESPACE: 'otp_challenge',
    CACHE_TTL_SECONDS: 300,
    DEFAULT_TTL_SECONDS: 300, // 5 minutes
    RESEND_COOLDOWN_SECONDS: 60, // 1 minute
    MAX_VERIFICATION_ATTEMPTS: 3,
    OTP_LENGTH: 6,
    CHALLENGE_TOKEN_TTL_SECONDS: 900, // 15 minutes
};
