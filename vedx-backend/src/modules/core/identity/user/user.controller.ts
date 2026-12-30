import type { Request, Response } from 'express';
import { UserService } from './user.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';

export class UserController {
  static listMini = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.listMini(req.query as any);
    successResponse(res, data, 'Users retrieved successfully');
  });

  static getMiniById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const idOrIds = String(req.params.id);
    const isBatch = idOrIds.includes(',');

    if (isBatch) {
      const ids = idOrIds.split(',').filter(Boolean);
      const dataMap = (await UserService.getMiniById(ids)) as Record<string, any>;
      const list = dataMap ? Object.values(dataMap).filter(Boolean) : [];
      successResponse(res, list, 'Users retrieved successfully');
    } else {
      const data = await UserService.getMiniById(idOrIds);
      if (!data) {
        throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
      }
      successResponse(res, data, 'User retrieved successfully');
    }
  });

  static list = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.listUsers(req.query as any);
    successResponse(res, data, 'Users retrieved successfully');
  });

  static getById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.getById(String(req.params.id));
    successResponse(res, data, 'User retrieved successfully');
  });

  static getProfile = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const profile = await UserService.getFullProfile(String(req.params.id));
    successResponse(res, profile, 'User profile retrieved successfully', STATUS_CODES.OK);
  });

  static getMe = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const userId = (req as any).auth?.userId;
    if (!userId) {
      throw new AppError('Unauthorized', STATUS_CODES.UNAUTHORIZED);
    }
    const data = await UserService.getById(userId);
    successResponse(res, data, 'Profile retrieved successfully');
  });

  static update = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.updateUser(String(req.params.id), req.body);
    successResponse(res, data, 'User updated successfully');
  });

  static updatePrivacy = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.updatePrivacy({
      userId: String(req.params.id),
      isPrivate: Boolean(req.body.isPrivate),
    });
    successResponse(res, data, 'Privacy settings updated successfully');
  });

  static deleteUser = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.deleteUser(String(req.params.id));
    successResponse(res, data, 'User deleted successfully');
  });

  static restore = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.restore(String(req.params.id));
    successResponse(res, data, 'User restored successfully');
  });

  static block = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.block({
      userId: String(req.params.id),
      reason: req.body.reason,
    });
    successResponse(res, data, 'User blocked successfully');
  });

  static unblock = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.unblock(String(req.params.id));
    successResponse(res, data, 'User unblocked successfully');
  });

  static suspend = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.suspend({
      userId: String(req.params.id),
      reason: req.body.reason,
      duration: req.body.duration,
    });
    successResponse(res, data, 'User suspended successfully');
  });

  static activate = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.activate(String(req.params.id));
    successResponse(res, data, 'User activated successfully');
  });

  static changeEmail = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.changeEmail({
      userId: String(req.params.id),
      newEmail: req.body.newEmail,
      challengeToken: req.body.challengeToken,
    });
    successResponse(res, data, 'Email address updated successfully');
  });

  static changePhone = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.changePhone({
      userId: String(req.params.id),
      newPhone: req.body.newPhone,
      challengeToken: req.body.challengeToken,
    });
    successResponse(res, data, 'Phone number updated successfully');
  });

  static changeAadhaar = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const data = await UserService.changeAadhaar({
      userId: String(req.params.id),
      newAadhaar: req.body.newAadhaar,
      challengeToken: req.body.challengeToken,
    });
    successResponse(res, data, 'Aadhaar number updated successfully');
  });
}
