/**
 * Centralized Cache Namespaces and TTL Configurations for the Monolithic Backend.
 */
export const CACHE_NAMESPACES = {
    ORGANIZATION: 'org',
    CAMPUS: 'campus',
    ROLE: 'role',
    MEMBERSHIP: 'membership',
    USER: 'user',
    PERMISSION_ROLE: 'perm:role',
    PERMISSION_USER: 'perm:user',
    SESSION: 'session',
    SESSION_USER: 'session_user',
    SESSION_ACTIVE: 'session_active',
    SESSION_ID: 'session_id',
    OTP: 'otp',
    OTP_COOLDOWN: 'otp_cooldown',
    OTP_CHALLENGE: 'otp_challenge',
    FILE: 'file',
    PERIOD: 'period',
};
export const CACHE_TTLS = {
    // Ephemeral / Hot TTLs
    SHORT: 300, // 5 minutes (volatile queries, active session lists)
    MEDIUM: 1800, // 30 minutes (role configs, active user permissions, member metadata)
    LONG: 3600, // 1 hour (organizations, campus info, periods, system lookups)
    // Session & Auth specifics
    SESSION_IDLE: 24 * 60 * 60, // 24 hours sliding idle timeout
    SESSION_MAX_LIFETIME: 7 * 24 * 60 * 60, // 7 days hard ceiling
    ACTIVE_SESSIONS_LIST: 120, // 2 minutes (prevent stale active sessions list)
    // OTP specific TTLs
    OTP_STATE: 300, // 5 minutes
    OTP_COOLDOWN: 60, // 60 seconds
    OTP_CHALLENGE: 900, // 15 minutes
};
