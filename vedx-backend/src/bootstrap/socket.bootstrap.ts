import { logger } from '../shared/observability/index.js';
import socketService from '../infrastructure/sockets/index.js';
import { Server as HttpServer } from 'http';

export default (server: HttpServer): void => {
  logger.info('🔌 Initializing Socket.IO...');
  socketService.init(server);
};
