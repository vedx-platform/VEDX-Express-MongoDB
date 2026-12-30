export { SessionStatus } from './session.enums.js';
import { SessionStatus } from './session.enums.js';
export const isSessionActive = (status) => {
    return status === SessionStatus.ACTIVE;
};
export const getStatusErrorMessage = (status) => {
    switch (status) {
        case SessionStatus.EXPIRED:
            return 'Session has expired due to inactivity. Please log in again.';
        case SessionStatus.REVOKED:
            return 'Access denied: Session revoked or logged out.';
        case SessionStatus.USER_BLOCKED:
        case SessionStatus.USER_SUSPENDED:
        case SessionStatus.USER_DELETED:
            return 'Access denied: User account suspended, blocked, or deleted.';
        case SessionStatus.ORG_BLOCKED:
        case SessionStatus.ORG_SUSPENDED:
            return 'Access denied: Organization suspended or blocked.';
        case SessionStatus.CAMPUS_BLOCKED:
        case SessionStatus.CAMPUS_SUSPENDED:
            return 'Access denied: Campus suspended or blocked.';
        case SessionStatus.MEMBERSHIP_BLOCKED:
        case SessionStatus.MEMBERSHIP_SUSPENDED:
        case SessionStatus.MEMBERSHIP_REVOKED:
            return 'Access denied: Membership suspended or revoked.';
        default:
            return 'Access denied: Session is not active.';
    }
};
export const SESSION_CONSTANTS = {
    CACHE_NAMESPACE: 'session',
    USER_SESSIONS_NAMESPACE: 'session_user',
    ACTIVE_SESSIONS_NAMESPACE: 'session_active',
    SESSION_ID_NAMESPACE: 'session_id',
    TOKEN_PREFIX: 'vdx_',
    TOKEN_BYTE_LENGTH: 32,
    IDLE_TIMEOUT_SECONDS: 24 * 60 * 60, // 24 hours sliding inactivity timeout
    MAX_LIFETIME_SECONDS: 7 * 24 * 60 * 60, // 7 days maximum session lifetime
    ACTIVE_SESSIONS_TTL_SECONDS: 120, // 2 minutes
    SESSION_ID_TTL_SECONDS: 300, // 5 minutes
    ACTIVITY_UPDATE_INTERVAL_SECONDS: 5 * 60, // 5 minutes activity write-back throttle
    MAX_SESSIONS_PER_USER: 5,
};
