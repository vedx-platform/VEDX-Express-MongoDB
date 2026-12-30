import crypto from 'crypto';
import type { Request, Response, NextFunction } from 'express';
import { AppError } from '../errors/app-error.js';
import { STATUS_CODES } from '../constants/status-codes.js';
import {
  SessionService,
  SessionStatus,
  getStatusErrorMessage,
  type CachedSessionDto,
} from '../../modules/core/identity/session/index.js';

export interface AuthContext {
  tokenHash: string;
  sessionId: string;
  userId: string;
  isAdmin: boolean;
  membershipId: string | null;
  roleId: string | null;
  organizationId: string | null;
  campusId: string | null;
  deviceId: string;
  status: SessionStatus;
  permissions: string;
  organizationPermissions: Record<string, string>;
  ip: string;
}

export interface AuthenticatedRequest extends Request {
  auth: AuthContext;
}

export const toAuthContext = (
  tokenHash: string,
  session: CachedSessionDto,
  ip: string,
): AuthContext => ({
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

export const authenticate = async (
  req: Request,
  _res: Response,
  next: NextFunction,
): Promise<void> => {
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

  let session: CachedSessionDto | null = null;
  try {
    session = await SessionService.validateSessionByTokenHash(tokenHash, req.ip || '');
  } catch (error) {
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
