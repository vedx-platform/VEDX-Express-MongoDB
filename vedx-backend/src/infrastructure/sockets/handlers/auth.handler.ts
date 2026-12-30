import { Server, Socket } from 'socket.io';
import { logger } from '../../../shared/observability/index.js';

export default async (
  _io: Server,
  socket: Socket & { decoded?: Record<string, any> },
): Promise<void> => {
  const { decoded } = socket;
  if (!decoded) return;

  try {
    const permissions = decoded.permissions || '0';
    const isAdmin = Boolean(decoded.isAdmin);
    logger.info(
      `⚡ Emitted auth:init to socket ${socket.id} for user ${decoded.userId} with permissions: ${permissions}, isAdmin: ${isAdmin}`,
    );
    // Emit to the connecting socket using the permissions and admin status from the authenticated session
    socket.emit('auth:init', {
      permissions,
      isAdmin,
    });
  } catch (err) {
    logger.error(
      { err, socketId: socket.id },
      `❌ Error initializing auth for socket ${socket.id}`,
    );
  }
};
