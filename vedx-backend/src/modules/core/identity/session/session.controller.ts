import type { Request, Response } from 'express';
import { SessionService } from './session.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { AppError } from '../../../../shared/errors/app-error.js';

export class SessionController {
  private static extractAuth(req: Request): { tokenHash?: string; userId: string } {
    const auth = (req as any).auth;
    const tokenHash = auth?.tokenHash;
    const userId = auth?.userId;
    if (!userId) {
      throw new AppError('Unauthorized: User context missing', STATUS_CODES.UNAUTHORIZED);
    }
    return { tokenHash, userId };
  }

  static logout = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const { tokenHash } = SessionController.extractAuth(req);
    const result = await SessionService.logoutSession(tokenHash);
    successResponse(res, result, 'Logged out successfully', STATUS_CODES.OK);
  });

  static logoutAll = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const { userId } = SessionController.extractAuth(req);
    const result = await SessionService.logoutAllUserSessions(userId);
    successResponse(res, result, 'Logged out from all devices', STATUS_CODES.OK);
  });

  static getActiveSessions = asyncHandlerUtil(
    async (req: Request, res: Response): Promise<void> => {
      const { userId } = SessionController.extractAuth(req);
      const result = await SessionService.getActiveSessions(userId);
      successResponse(res, result, 'Active sessions retrieved successfully', STATUS_CODES.OK);
    },
  );

  static getUserSessions = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const { userId } = SessionController.extractAuth(req);
    const result = await SessionService.getUserSessions(userId);
    successResponse(res, result, 'User sessions retrieved successfully', STATUS_CODES.OK);
  });

  static getById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const id = String(req.params.id || req.params.sessionId);
    const session = await SessionService.getById(id);
    successResponse(res, session, 'Session retrieved successfully', STATUS_CODES.OK);
  });

  static revokeSession = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const { userId } = SessionController.extractAuth(req);
    const id = String(req.params.sessionId || req.params.id);
    const result = await SessionService.revokeSessionById(userId, id);
    successResponse(res, result, 'Session revoked successfully', STATUS_CODES.OK);
  });

  static revokeAll = SessionController.logoutAll;
}

export default SessionController;
