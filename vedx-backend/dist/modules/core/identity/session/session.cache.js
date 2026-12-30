import { cacheService } from '../../../../shared/services/cache.service.js';
import { SESSION_CONSTANTS } from './session.constants.js';
export class SessionCache {
    /* ==================== TOKEN OPERATIONS ==================== */
    static async cacheSession(tokenHash, sessionDoc, ttlSeconds = SESSION_CONSTANTS.IDLE_TIMEOUT_SECONDS) {
        return cacheService.set(SESSION_CONSTANTS.CACHE_NAMESPACE, `token:${tokenHash}`, sessionDoc, ttlSeconds);
    }
    static async getSession(tokenHash) {
        return cacheService.get(SESSION_CONSTANTS.CACHE_NAMESPACE, `token:${tokenHash}`);
    }
    static async refreshSessionTtl(tokenHash, ttlSeconds) {
        return cacheService.expire(SESSION_CONSTANTS.CACHE_NAMESPACE, `token:${tokenHash}`, ttlSeconds);
    }
    static async linkSessionToUser(userId, tokenHash) {
        // Memory leak fix: Automatically attach MAX_LIFETIME_SECONDS TTL to the user sessions Set
        const added = await cacheService.sAdd(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId, tokenHash, SESSION_CONSTANTS.MAX_LIFETIME_SECONDS);
        return added > 0;
    }
    static async revokeSession(tokenHash, userId) {
        await cacheService.del(SESSION_CONSTANTS.CACHE_NAMESPACE, `token:${tokenHash}`);
        if (userId) {
            await cacheService.sRem(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId, tokenHash);
        }
        return true;
    }
    static async getUserSessionTokens(userId) {
        return cacheService.sMembers(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId);
    }
    static async revokeAllUserSessions(userId) {
        const tokenHashes = await this.getUserSessionTokens(userId);
        if (tokenHashes.length > 0) {
            await cacheService.delMany(SESSION_CONSTANTS.CACHE_NAMESPACE, tokenHashes.map((h) => `token:${h}`));
        }
        await cacheService.del(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId);
        return true;
    }
    static async batchEvictTokens(tokenHashes, userId) {
        if (tokenHashes.length === 0)
            return true;
        await cacheService.delMany(SESSION_CONSTANTS.CACHE_NAMESPACE, tokenHashes.map((h) => `token:${h}`));
        if (userId) {
            await cacheService.sRem(SESSION_CONSTANTS.USER_SESSIONS_NAMESPACE, userId, tokenHashes);
        }
        return true;
    }
    /* ==================== ACTIVE SESSIONS LIST CACHING ==================== */
    static async cacheActiveSessions(userId, sessionsData, ttlSeconds = SESSION_CONSTANTS.ACTIVE_SESSIONS_TTL_SECONDS) {
        return cacheService.set(SESSION_CONSTANTS.ACTIVE_SESSIONS_NAMESPACE, userId, sessionsData, ttlSeconds);
    }
    static async getActiveSessions(userId) {
        return cacheService.get(SESSION_CONSTANTS.ACTIVE_SESSIONS_NAMESPACE, userId);
    }
    static async invalidateActiveSessions(userId) {
        return cacheService.del(SESSION_CONSTANTS.ACTIVE_SESSIONS_NAMESPACE, userId);
    }
    /* ==================== SESSION BY ID CACHING ==================== */
    static async cacheSessionById(sessionId, sessionDoc, ttlSeconds = SESSION_CONSTANTS.SESSION_ID_TTL_SECONDS) {
        return cacheService.set(SESSION_CONSTANTS.SESSION_ID_NAMESPACE, sessionId, sessionDoc, ttlSeconds);
    }
    static async getSessionById(sessionId) {
        return (await cacheService.get(SESSION_CONSTANTS.SESSION_ID_NAMESPACE, sessionId));
    }
    static async invalidateSessionById(sessionId) {
        return cacheService.del(SESSION_CONSTANTS.SESSION_ID_NAMESPACE, sessionId);
    }
}
