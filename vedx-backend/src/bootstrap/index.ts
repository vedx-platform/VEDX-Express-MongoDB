import database from './database.bootstrap.js';
import redis from './redis.bootstrap.js';
import storage from './storage.bootstrap.js';
import cron from './cron.bootstrap.js';
import socket from './socket.bootstrap.js';
import { startDeleteFileWorker } from '../infrastructure/queue/index.js';
import { startFileProcessWorker } from '../modules/core/platform/file/index.js';
import { logger } from '../shared/observability/index.js';
import { Server as HttpServer } from 'http';

export default async (server?: HttpServer): Promise<void> => {
  logger.info('🛠️Bootstrapping application...');
  await database();
  await redis();
  await storage();
  await startDeleteFileWorker();
  startFileProcessWorker();
  await cron();
  if (server) {
    socket(server);
  }
  logger.info('✅  Bootstrap complete');
};
