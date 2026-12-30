import { Redis } from 'ioredis';
import config from '../../config/index.js';

export const createQueueRedisConnection = (): Redis => {
  return new Redis(config.redisUri, {
    maxRetriesPerRequest: null,
    enableReadyCheck: false,
  });
};
