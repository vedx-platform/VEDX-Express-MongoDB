import crypto from 'crypto';
import { SessionService, SessionStatus } from '../../../modules/core/identity/session/index.js';
import { logger } from '../../../shared/observability/index.js';
export const socketAuth = async (socket, next) => {
    logger.info(`🔌 Socket: Handshake query received keys: ${Object.keys(socket.handshake.query || {})}`);
    const queryToken = socket.handshake.query?.token;
    const authHeader = socket.handshake.auth?.token;
    const rawToken = queryToken || authHeader;
    if (rawToken && typeof rawToken === 'string') {
        const token = rawToken.trim();
        try {
            logger.info(`🔌 Socket: Authenticating token (length=${token.length}, prefix=${token.substring(0, 10)}...)`);
            const tokenHash = crypto.createHash('sha256').update(token).digest('hex');
            const session = await SessionService.validateSessionByTokenHash(tokenHash);
            if (!session) {
                logger.error('❌ Socket authentication error: No session found or session expired');
                return next(new Error('Authentication error'));
            }
            if (session.status !== SessionStatus.ACTIVE) {
                logger.error(`❌ Socket authentication error: Session status is not active (status=${session.status})`);
                return next(new Error('Authentication error'));
            }
            const sessionId = String(session.id || '');
            socket.decoded = {
                token,
                sessionId,
                userId: session.userId,
                isAdmin: session.isAdmin,
                membershipId: session.membershipId,
                roleId: session.roleId,
                organizationId: session.organizationId,
                campusId: session.campusId,
                permissions: session.permissions,
            };
            logger.info(`🔌 Socket: Authentication successful! userId=${socket.decoded.userId}, membershipId=${socket.decoded.membershipId}`);
            next();
        }
        catch (err) {
            logger.error({ err }, '❌ Socket authentication error');
            return next(new Error('Authentication error'));
        }
    }
    else {
        logger.error('❌ Socket authentication error: No token in handshake query or auth');
        next(new Error('Authentication error'));
    }
};
export default socketAuth;
