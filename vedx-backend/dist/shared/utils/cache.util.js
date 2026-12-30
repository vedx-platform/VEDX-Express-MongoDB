import crypto from 'crypto';
import { redis } from './redis.util.js';
import { logger } from '../observability/index.js';
/**
 * MD5 hashing utility for cache keys
 */
export const hashString = (str) => {
    return crypto.createHash('md5').update(str).digest('hex').slice(0, 16);
};
/**
 * Reusable parameter-based cache key generator
 */
export const generateParamsKey = (prefix, params, listPrefix = 'list') => {
    const sortedParams = Object.keys(params)
        .sort()
        .reduce((acc, key) => {
        if (params[key] !== undefined && params[key] !== null && params[key] !== '') {
            acc[key] = params[key];
        }
        return acc;
    }, {});
    const hash = hashString(JSON.stringify(sortedParams));
    return `${prefix}${listPrefix}:${hash}`;
};
/**
 * Distributed Cache Mutex Lock (Stampede Prevention)
 */
export const withCacheLock = async ({ cacheKey, cacheGetter, cacheSetter, dbFetcher, lockTimeout = 5000, maxRetries = 10, retryDelay = 50, }) => {
    // 1. Attempt cache lookup first
    let cachedData = await cacheGetter();
    if (cachedData) {
        return cachedData;
    }
    const lockKey = `lock:${cacheKey}`;
    const lockValue = crypto.randomUUID();
    for (let attempt = 1; attempt <= maxRetries; attempt++) {
        // Attempt to acquire distributed lock
        // 'NX' ensures key is set only if it does not exist
        // 'PX' sets expiration time in milliseconds
        const acquired = await redis.set(lockKey, lockValue, 'PX', lockTimeout, 'NX');
        if (acquired === 'OK') {
            try {
                // Recheck cache after lock acquisition
                cachedData = await cacheGetter();
                if (cachedData) {
                    return cachedData;
                }
                // Fetch from database
                const dbData = await dbFetcher();
                // Populate cache if data was found
                if (dbData) {
                    await cacheSetter(dbData);
                }
                return dbData;
            }
            finally {
                // Safe lock release using Lua script to prevent releasing others' locks
                const releaseScript = `
          if redis.call("get", KEYS[1]) == ARGV[1] then
            return redis.call("del", KEYS[1])
          else
            return 0
          end
        `;
                try {
                    await redis.eval(releaseScript, 1, lockKey, lockValue);
                }
                catch (err) {
                    logger.error(`Failed to release lock for key ${lockKey}:`, err);
                }
            }
        }
        // Wait briefly before retrying, introducing jitter to prevent lockstep polling
        const jitter = Math.floor(Math.random() * 20);
        await new Promise((resolve) => setTimeout(resolve, retryDelay + jitter));
        // After waiting, check cache again before trying to lock
        cachedData = await cacheGetter();
        if (cachedData) {
            return cachedData;
        }
    }
    // Fallback: Stagger direct database queries using a randomized jitter delay
    // to prevent a simultaneous database stampede if many requests exhaust retries.
    const finalJitter = Math.floor(Math.random() * 500);
    await new Promise((resolve) => setTimeout(resolve, finalJitter));
    // Recheck cache one last time after the jitter delay
    cachedData = await cacheGetter();
    if (cachedData) {
        return cachedData;
    }
    logger.warn(`Lock retry limit reached for key ${cacheKey}. Staggered fallback to database query.`);
    return await dbFetcher();
};
