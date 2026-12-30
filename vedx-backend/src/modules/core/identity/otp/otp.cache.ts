import { cacheService } from '../../../../shared/services/cache.service.js';
import type { OtpState, ChallengeTokenPayload } from './otp.types.js';
import { OTP_CONSTANTS } from './otp.constants.js';

export class OtpCache {
  private static getCompositeKey(phone: string, purpose: string): string {
    return `${purpose}:${phone}`;
  }

  static async set(phone: string, purpose: string, state: OtpState): Promise<void> {
    const compositeKey = this.getCompositeKey(phone, purpose);
    const fullOtpKey = cacheService.formatKey(OTP_CONSTANTS.CACHE_NAMESPACE, compositeKey);
    const fullCooldownKey = cacheService.formatKey(
      OTP_CONSTANTS.COOLDOWN_CACHE_NAMESPACE,
      compositeKey,
    );

    const pipeline = cacheService.pipeline();
    pipeline.set(fullOtpKey, JSON.stringify(state), 'EX', OTP_CONSTANTS.DEFAULT_TTL_SECONDS);
    pipeline.set(fullCooldownKey, '1', 'EX', OTP_CONSTANTS.RESEND_COOLDOWN_SECONDS);
    await pipeline.exec();
  }

  static async get(phone: string, purpose: string): Promise<OtpState | null> {
    const key = this.getCompositeKey(phone, purpose);
    return cacheService.get<OtpState>(OTP_CONSTANTS.CACHE_NAMESPACE, key);
  }

  static async update(phone: string, purpose: string, state: OtpState): Promise<void> {
    const key = this.getCompositeKey(phone, purpose);
    const ttl = await cacheService.ttl(OTP_CONSTANTS.CACHE_NAMESPACE, key);
    const remainingTtl = ttl > 0 ? ttl : OTP_CONSTANTS.DEFAULT_TTL_SECONDS;
    await cacheService.set(OTP_CONSTANTS.CACHE_NAMESPACE, key, state, remainingTtl);
  }

  static async delete(phone: string, purpose: string): Promise<void> {
    const key = this.getCompositeKey(phone, purpose);
    await cacheService.del(OTP_CONSTANTS.CACHE_NAMESPACE, key);
  }

  static async getRemainingCooldown(phone: string, purpose: string): Promise<number> {
    const key = this.getCompositeKey(phone, purpose);
    const ttl = await cacheService.ttl(OTP_CONSTANTS.COOLDOWN_CACHE_NAMESPACE, key);
    return ttl > 0 ? ttl : 0;
  }

  /* =========================================================
     CHALLENGE TOKEN MANAGEMENT
  ========================================================= */

  static async setChallenge(
    tokenHash: string,
    payload: ChallengeTokenPayload,
    ttlSeconds = OTP_CONSTANTS.CHALLENGE_TOKEN_TTL_SECONDS,
  ): Promise<void> {
    await cacheService.set(OTP_CONSTANTS.CHALLENGE_CACHE_NAMESPACE, tokenHash, payload, ttlSeconds);
  }

  static async getChallenge(tokenHash: string): Promise<ChallengeTokenPayload | null> {
    return cacheService.get<ChallengeTokenPayload>(
      OTP_CONSTANTS.CHALLENGE_CACHE_NAMESPACE,
      tokenHash,
    );
  }

  static async deleteChallenge(tokenHash: string): Promise<void> {
    await cacheService.del(OTP_CONSTANTS.CHALLENGE_CACHE_NAMESPACE, tokenHash);
  }
}
