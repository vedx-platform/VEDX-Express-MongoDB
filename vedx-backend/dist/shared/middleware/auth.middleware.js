import crypto from 'crypto';
import { AppError } from '../errors/app-error.js';
import { STATUS_CODES } from '../constants/status-codes.js';
import { SessionService, SessionStatus, getStatusErrorMessage, } from '../../modules/core/identity/session/index.js';
export const toAuthContext = (tokenHash, session, ip) => ({
    tokenHash,
    sessionId: session.id,
    userId: session.userId,
    isAdmin: session.isAdmin,
    membershipId: session.membershipId,
    roleId: session.roleId,
    organizationId: session.organizationId,
    campusId: session.campusId,
    deviceId: session.deviceId,
    status: session.status,
    permissions: session.permissions,
    organizationPermissions: session.organizationPermissions || {},
    ip,
});
export const authenticate = async (req, _res, next) => {
    /* =========================
       1. Extract Opaque Bearer Token
    ========================= */
    const authHeader = req.headers.authorization;
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
        return next(new AppError('Access token missing', STATUS_CODES.UNAUTHORIZED));
    }
    const rawToken = authHeader.slice(7).trim();
    if (!rawToken) {
        return next(new AppError('Invalid token format', STATUS_CODES.UNAUTHORIZED));
    }
    /* =========================
       2. Hash Token & Validate Stateful Session (Two-Tier Redis + DB)
    ========================= */
    const tokenHash = crypto.createHash('sha256').update(rawToken).digest('hex');
    let session = null;
    try {
        session = await SessionService.validateSessionByTokenHash(tokenHash, req.ip || '');
    }
    catch (error) {
        return next(error);
    }
    if (!session) {
        return next(new AppError('Session invalid, expired, or revoked', STATUS_CODES.UNAUTHORIZED));
    }
    /* =========================
       3. Validate Stateful Status
    ========================= */
    if (session.status !== SessionStatus.ACTIVE) {
        return next(new AppError(getStatusErrorMessage(session.status), STATUS_CODES.FORBIDDEN));
    }
    /* =========================
       4. Attach Typed Auth Context
    ========================= */
    req.auth = toAuthContext(tokenHash, session, req.ip || '');
    next();
};
export default authenticate;
