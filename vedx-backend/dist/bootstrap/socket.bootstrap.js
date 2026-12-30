import { logger } from '../shared/observability/index.js';
import socketService from '../infrastructure/sockets/index.js';
export default (server) => {
    logger.info('🔌 Initializing Socket.IO...');
    socketService.init(server);
};
