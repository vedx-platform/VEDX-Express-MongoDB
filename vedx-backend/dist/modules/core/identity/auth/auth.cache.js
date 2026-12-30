import { cacheService } from '../../../../shared/services/cache.service.js';
import { AUTH_CONSTANTS } from './auth.constants.js';
export class AuthCache {
    static getKey(phone) {
        return `${AUTH_CONSTANTS.CACHE_NAMESPACE}:reg:${phone}`;
    }
    static async setRegistration(phone, payload) {
        await cacheService.set(this.getKey(phone), payload, AUTH_CONSTANTS.REGISTRATION_CACHE_TTL_SECONDS);
    }
    static async getRegistration(phone) {
        return cacheService.get(this.getKey(phone));
    }
    static async deleteRegistration(phone) {
        await cacheService.invalidate(this.getKey(phone));
    }
}
