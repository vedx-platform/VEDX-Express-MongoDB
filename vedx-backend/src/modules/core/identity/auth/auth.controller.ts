import type { Request, Response } from 'express';
import { AuthService } from './auth.service.js';
import { UserService } from '../user/index.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { AuthenticatedRequest } from '../../../../shared/middleware/auth.middleware.js';

export class AuthController {
  static completeRegistration = asyncHandlerUtil(
    async (req: Request, res: Response): Promise<void> => {
      const result = await AuthService.completeRegistration(req.body);
      successResponse(res, result, 'Registration completed successfully', STATUS_CODES.CREATED);
    },
  );

  static getLoginAccounts = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const result = await AuthService.getLoginAccounts(req.body);
    successResponse(res, result, 'Eligible login accounts retrieved successfully', STATUS_CODES.OK);
  });

  static loginWithPassword = asyncHandlerUtil(
    async (req: Request, res: Response): Promise<void> => {
      const ip = req.ip || '';
      const userAgent = req.get('user-agent') || '';
      const deviceId = req.get('x-device-id') || req.body.deviceId || '';
      const deviceName = req.get('x-device-name') || req.body.deviceName || '';

      const result = await AuthService.loginWithPassword({
        username: req.body.username,
        password: req.body.password,
        challengeToken: req.body.challengeToken,
        ip,
        userAgent,
        deviceId,
        deviceName,
      });
      successResponse(res, result, 'Login successful', STATUS_CODES.OK);
    },
  );

  static switchMembership = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const authReq = req as AuthenticatedRequest;
    const userId = authReq.auth?.userId || '';
    const sessionId = authReq.auth?.sessionId || '';

    const result = await AuthService.switchMembership({
      userId,
      sessionId,
      membershipId: req.body.membershipId,
    });
    successResponse(res, result, 'Membership switched successfully', STATUS_CODES.OK);
  });

  static changePassword = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const authReq = req as AuthenticatedRequest;
    const userId = authReq.auth?.userId || '';
    const result = await AuthService.changePassword({
      userId,
      oldPassword: req.body.oldPassword,
      newPassword: req.body.newPassword,
    });
    successResponse(res, result, 'Password changed successfully', STATUS_CODES.OK);
  });

  static resetPassword = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const result = await AuthService.resetPassword(req.body);
    successResponse(res, result, 'Password reset successful', STATUS_CODES.OK);
  });

  static getMe = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const authReq = req as AuthenticatedRequest;
    const userId = authReq.auth?.userId;
    if (!userId) {
      throw new AppError('Unauthorized', STATUS_CODES.UNAUTHORIZED);
    }
    const user = await UserService.getById(userId);
    successResponse(res, user, 'User profile retrieved successfully', STATUS_CODES.OK);
  });
}
