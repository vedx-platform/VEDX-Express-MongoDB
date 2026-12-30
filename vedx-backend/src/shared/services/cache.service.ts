import { redis } from '../../bootstrap/redis.bootstrap.js';
import type { ChainableCommander, Redis } from 'ioredis';
import { logger } from '../observability/index.js';

export class CacheService {
  private readonly clientInstance: Redis;
  private readonly prefix: string;

  constructor(client: Redis = redis, prefix: string = 'vedx') {
    this.clientInstance = client;
    this.prefix = prefix;
  }

  /**
   * Formats a raw key with the global application prefix and namespace.
   * e.g., formatKey('user', '123') => 'vedx:user:123'
   */
  public formatKey(namespace: string, key: string): string {
    return key ? `${this.prefix}:${namespace}:${key}` : `${this.prefix}:${namespace}`;
  }

  /**
   * Accessor to the underlying Redis instance for specialized operations.
   */
  public get client(): Redis {
    return this.clientInstance;
  }

  /* ==========================================================================
     1. KEY-VALUE OPERATIONS (Strings / JSON)
     ========================================================================== */

  /**
   * Retrieves and deserializes a value from the cache.
   */
  async get<T>(namespace: string, key: string): Promise<T | null> {
    try {
      const fullKey = this.formatKey(namespace, key);
      const data = await this.clientInstance.get(fullKey);
      if (!data) return null;
      return JSON.parse(data) as T;
    } catch (error: any) {
      logger.error({ err: error, namespace, key }, `[CacheService] Failed GET key "${key}"`);
      return null;
    }
  }

  /**
   * Serializes and sets a value in the cache with an optional TTL in seconds.
   */
  async set<T>(namespace: string, key: string, value: T, ttlSeconds?: number): Promise<boolean> {
    try {
      const fullKey = this.formatKey(namespace, key);
      const payload = JSON.stringify(value);

      if (ttlSeconds && ttlSeconds > 0) {
        await this.clientInstance.set(fullKey, payload, 'EX', ttlSeconds);
      } else {
        await this.clientInstance.set(fullKey, payload);
      }
      return true;
    } catch (error: any) {
      logger.error({ err: error, namespace, key }, `[CacheService] Failed SET key "${key}"`);
      return false;
    }
  }

  /**
   * Retrieves multiple items in parallel using MGET.
   */
  async mGet<T>(namespace: string, keys: string[]): Promise<(T | null)[]> {
    if (keys.length === 0) return [];
    try {
      const fullKeys = keys.map((k) => this.formatKey(namespace, k));
      const results = await this.clientInstance.mget(fullKeys);
      return results.map((item) => (item ? (JSON.parse(item) as T) : null));
    } catch (error: any) {
      logger.error({ err: error, namespace }, '[CacheService] Failed MGET keys');
      return keys.map(() => null);
    }
  }

  /**
   * Asynchronously deletes (unlinks) a single key from Redis in O(1) non-blocking time.
   */
  async del(namespace: string, key: string): Promise<boolean> {
    try {
      const fullKey = this.formatKey(namespace, key);
      const result = await this.clientInstance.unlink(fullKey);
      return result > 0;
    } catch (error: any) {
      logger.error({ err: error, namespace, key }, `[CacheService] Failed UNLINK key "${key}"`);
      return false;
    }
  }

  /**
   * Asynchronously deletes (unlinks) multiple keys from Redis in O(1) non-blocking time.
   */
  async delMany(namespace: string, keys: string[]): Promise<number> {
    if (keys.length === 0) return 0;
    try {
      const fullKeys = keys.map((k) => this.formatKey(namespace, k));
      return await this.clientInstance.unlink(...fullKeys);
    } catch (error: any) {
      logger.error(
        { err: error, namespace, keysCount: keys.length },
        '[CacheService] Failed UNLINK keys',
      );
      return 0;
    }
  }

  /**
   * Safe, non-blocking pattern deletion using cursor-based SCAN iteration and UNLINK.
   * Replaces dangerous, synchronous redis.keys() which blocks the Redis event loop.
   */
  async delPattern(namespace: string, pattern: string): Promise<number> {
    const fullPattern = this.formatKey(namespace, pattern);
    let totalDeleted = 0;
    let cursor = '0';

    try {
      do {
        // Scan in non-blocking batches of 100 keys
        const [nextCursor, matchedKeys] = await this.clientInstance.scan(
          cursor,
          'MATCH',
          fullPattern,
          'COUNT',
          100,
        );
        cursor = nextCursor;

        if (matchedKeys.length > 0) {
          const unlinked = await this.clientInstance.unlink(...matchedKeys);
          totalDeleted += unlinked;
        }
      } while (cursor !== '0');

      return totalDeleted;
    } catch (error: any) {
      logger.error(
        { err: error, namespace, pattern },
        `[CacheService] Failed non-blocking SCAN/UNLINK for pattern "${pattern}"`,
      );
      return totalDeleted;
    }
  }

  /* ==========================================================================
     2. SET OPERATIONS (With automatic TTL enforcement)
     ========================================================================== */

  /**
   * Adds one or more members to a Redis Set.
   * Automatically sets/refreshes TTL on the set key to prevent unbounded memory leaks.
   */
  async sAdd(
    namespace: string,
    key: string,
    members: string | number | (string | number)[],
    ttlSeconds?: number,
  ): Promise<number> {
    const memberArray = Array.isArray(members) ? members : [members];
    if (memberArray.length === 0) return 0;

    try {
      const fullKey = this.formatKey(namespace, key);
      const strMembers = memberArray.map(String);

      if (ttlSeconds && ttlSeconds > 0) {
        const pipeline = this.clientInstance.pipeline();
        pipeline.sadd(fullKey, ...strMembers);
        pipeline.expire(fullKey, ttlSeconds);
        const results = await pipeline.exec();
        const saddResult = results?.[0]?.[1];
        return typeof saddResult === 'number' ? saddResult : 0;
      }

      return await this.clientInstance.sadd(fullKey, ...strMembers);
    } catch (error: any) {
      logger.error({ err: error, namespace, key }, `[CacheService] Failed SADD on key "${key}"`);
      return 0;
    }
  }

  /**
   * Removes members from a Redis Set.
   */
  async sRem(
    namespace: string,
    key: string,
    members: string | number | (string | number)[],
  ): Promise<number> {
    const memberArray = Array.isArray(members) ? members : [members];
    if (memberArray.length === 0) return 0;

    try {
      const fullKey = this.formatKey(namespace, key);
      return await this.clientInstance.srem(fullKey, ...memberArray.map(String));
    } catch (error: any) {
      logger.error({ err: error, namespace, key }, `[CacheService] Failed SREM on key "${key}"`);
      return 0;
    }
  }

  /**
   * Returns all members of a Redis Set.
   */
  async sMembers(namespace: string, key: string): Promise<string[]> {
    try {
      const fullKey = this.formatKey(namespace, key);
      return await this.clientInstance.smembers(fullKey);
    } catch (error: any) {
      logger.error(
        { err: error, namespace, key },
        `[CacheService] Failed SMEMBERS on key "${key}"`,
      );
      return [];
    }
  }

  /**
   * Checks if a member exists in a Redis Set.
   */
  async sIsMember(namespace: string, key: string, member: string | number): Promise<boolean> {
    try {
      const fullKey = this.formatKey(namespace, key);
      const isMember = await this.clientInstance.sismember(fullKey, String(member));
      return isMember === 1;
    } catch (error: any) {
      logger.error(
        { err: error, namespace, key },
        `[CacheService] Failed SISMEMBER on key "${key}"`,
      );
      return false;
    }
  }

  /* ==========================================================================
     3. TTL & EXPIRATION
     ========================================================================== */

  async expire(namespace: string, key: string, ttlSeconds: number): Promise<boolean> {
    try {
      const fullKey = this.formatKey(namespace, key);
      const res = await this.clientInstance.expire(fullKey, ttlSeconds);
      return res === 1;
    } catch (error: any) {
      logger.error({ err: error, namespace, key }, `[CacheService] Failed EXPIRE on key "${key}"`);
      return false;
    }
  }

  async ttl(namespace: string, key: string): Promise<number> {
    try {
      const fullKey = this.formatKey(namespace, key);
      return await this.clientInstance.ttl(fullKey);
    } catch (error: any) {
      logger.error({ err: error, namespace, key }, `[CacheService] Failed TTL on key "${key}"`);
      return -1;
    }
  }

  /* ==========================================================================
     4. PIPELINES (Atomic batch execution)
     ========================================================================== */

  public pipeline(): ChainableCommander {
    return this.clientInstance.pipeline();
  }

  /* ==========================================================================
     5. HEALTH CHECK
     ========================================================================== */

  static async ping(): Promise<string> {
    return redis.ping();
  }
}

/**
 * Shared production-grade singleton instance for the monolithic backend.
 */
export const cacheService = new CacheService();
export default cacheService;
