import { Server as SocketServer } from 'socket.io';
import { socketAuth } from './middleware/auth.socket.js';
import chatHandler from './handlers/chat.handler.js';
import authHandler from './handlers/auth.handler.js';
import { logger } from '../../shared/observability/index.js';
let io = null;
export default {
    init: (httpServer) => {
        io = new SocketServer(httpServer, {
            cors: {
                origin: '*',
                methods: ['GET', 'POST'],
            },
        });
        io.use(socketAuth);
        io.on('connection', (socket) => {
            logger.info(`🔌 Socket connected: ${socket.id}`);
            logger.info(`🔌 Decoded session details: userId=${socket.decoded?.userId}, membershipId=${socket.decoded?.membershipId}`);
            if (socket.decoded?.userId) {
                const userRoom = socket.decoded.userId.toString();
                socket.join(userRoom);
                logger.info(`🔌 Socket ${socket.id} joined user room: ${userRoom}`);
            }
            if (socket.decoded?.membershipId) {
                const membershipRoom = socket.decoded.membershipId.toString();
                socket.join(membershipRoom);
                logger.info(`🔌 Socket ${socket.id} joined membership room: ${membershipRoom}`);
            }
            authHandler(io, socket);
            chatHandler(io, socket);
            socket.on('disconnect', (reason) => {
                logger.info(`❌ Socket disconnected: ${socket.id}, reason: ${reason}`);
            });
        });
        return io;
    },
    getIO: () => {
        if (!io) {
            throw new Error('Socket.io not initialized!');
        }
        return io;
    },
    close: async () => {
        if (io) {
            logger.info('Closing Socket.io server...');
            await new Promise((resolve) => {
                io.close(() => {
                    logger.info('✅ Socket.io server closed');
                    resolve();
                });
            });
            io = null;
        }
    },
};
