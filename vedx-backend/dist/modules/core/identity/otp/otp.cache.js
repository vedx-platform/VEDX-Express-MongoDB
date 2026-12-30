import { cacheService } from '../../../../shared/services/cache.service.js';
import { OTP_CONSTANTS } from './otp.constants.js';
export class OtpCache {
    static getCompositeKey(phone, purpose) {
        return `${purpose}:${phone}`;
    }
    static async set(phone, purpose, state) {
        const compositeKey = this.getCompositeKey(phone, purpose);
        const fullOtpKey = cacheService.formatKey(OTP_CONSTANTS.CACHE_NAMESPACE, compositeKey);
        const fullCooldownKey = cacheService.formatKey(OTP_CONSTANTS.COOLDOWN_CACHE_NAMESPACE, compositeKey);
        const pipeline = cacheService.pipeline();
        pipeline.set(fullOtpKey, JSON.stringify(state), 'EX', OTP_CONSTANTS.DEFAULT_TTL_SECONDS);
        pipeline.set(fullCooldownKey, '1', 'EX', OTP_CONSTANTS.RESEND_COOLDOWN_SECONDS);
        await pipeline.exec();
    }
    static async get(phone, purpose) {
        const key = this.getCompositeKey(phone, purpose);
        return cacheService.get(OTP_CONSTANTS.CACHE_NAMESPACE, key);
    }
    static async update(phone, purpose, state) {
        const key = this.getCompositeKey(phone, purpose);
        const ttl = await cacheService.ttl(OTP_CONSTANTS.CACHE_NAMESPACE, key);
        const remainingTtl = ttl > 0 ? ttl : OTP_CONSTANTS.DEFAULT_TTL_SECONDS;
        await cacheService.set(OTP_CONSTANTS.CACHE_NAMESPACE, key, state, remainingTtl);
    }
    static async delete(phone, purpose) {
        const key = this.getCompositeKey(phone, purpose);
        await cacheService.del(OTP_CONSTANTS.CACHE_NAMESPACE, key);
    }
    static async getRemainingCooldown(phone, purpose) {
        const key = this.getCompositeKey(phone, purpose);
        const ttl = await cacheService.ttl(OTP_CONSTANTS.COOLDOWN_CACHE_NAMESPACE, key);
        return ttl > 0 ? ttl : 0;
    }
    /* =========================================================
       CHALLENGE TOKEN MANAGEMENT
    ========================================================= */
    static async setChallenge(tokenHash, payload, ttlSeconds = OTP_CONSTANTS.CHALLENGE_TOKEN_TTL_SECONDS) {
        await cacheService.set(OTP_CONSTANTS.CHALLENGE_CACHE_NAMESPACE, tokenHash, payload, ttlSeconds);
    }
    static async getChallenge(tokenHash) {
        return cacheService.get(OTP_CONSTANTS.CHALLENGE_CACHE_NAMESPACE, tokenHash);
    }
    static async deleteChallenge(tokenHash) {
        await cacheService.del(OTP_CONSTANTS.CHALLENGE_CACHE_NAMESPACE, tokenHash);
    }
}
