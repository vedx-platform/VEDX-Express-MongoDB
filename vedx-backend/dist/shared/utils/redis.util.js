import { redis } from '../../bootstrap/redis.bootstrap.js';
import { logger } from '../observability/index.js';
export { redis };
/* ========================= BASIC ========================= */
export const setKey = async (key, value, ttlSeconds) => {
    try {
        const data = typeof value === 'object' ? JSON.stringify(value) : String(value);
        return ttlSeconds ? redis.setex(key, ttlSeconds, data) : redis.set(key, data);
    }
    catch (err) {
        logger.error(`Redis SET failed [${key}] : ${err.message}`);
        throw err;
    }
};
export const getKey = async (key, { parseJson = false, refreshTtl = null } = {}) => {
    try {
        const data = await redis.get(key);
        if (!data)
            return null;
        if (refreshTtl) {
            await redis.expire(key, refreshTtl);
        }
        if (!parseJson)
            return data;
        try {
            return JSON.parse(data);
        }
        catch (err) {
            logger.warn(`Redis JSON parse failed [${key}]`);
            return data;
        }
    }
    catch (err) {
        logger.error(`Redis GET failed [${key}] : ${err.message}`);
        throw err;
    }
};
export const deleteKey = async (key) => {
    try {
        return redis.del(key);
    }
    catch (err) {
        logger.error(`Redis DEL failed [${key}] : ${err.message}`);
        throw err;
    }
};
export const deletePattern = async (pattern) => {
    try {
        const keys = await redis.keys(pattern);
        if (keys.length) {
            return await redis.del(keys);
        }
        return 0;
    }
    catch (err) {
        logger.error(`Redis deletePattern failed [${pattern}] : ${err.message}`);
        throw err;
    }
};
/* ========================= TTL ========================= */
export const setExpiry = async (key, ttlSeconds) => redis.expire(key, ttlSeconds);
export const getTTL = async (key) => redis.ttl(key);
/* ========================= SET ========================= */
export const addToSet = async (key, values) => redis.sadd(key, ...(Array.isArray(values) ? values : [values]));
export const removeFromSet = async (key, values) => redis.srem(key, ...(Array.isArray(values) ? values : [values]));
export const getSetMemberships = async (key) => redis.smembers(key);
/* ========================= SORTED SET ========================= */
export const addToSortedSet = async (key, score, value) => redis.zadd(key, score, value);
export const getSortedSetRange = async (key, start, stop) => redis.zrange(key, start, stop);
export const removeFromSortedSet = async (key, values) => redis.zrem(key, ...(Array.isArray(values) ? values : [values]));
/* ========================= HEALTH ========================= */
export const checkRedisHealth = async () => redis.ping();
