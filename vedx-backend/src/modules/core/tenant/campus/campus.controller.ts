import type { Request, Response } from 'express';
import type { AuthenticatedRequest } from '../../../../shared/types/express.js';
import { CampusService } from './campus.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';

export class CampusController {
  static listMini = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    if (req.query.ids) {
      const ids = (req.query.ids as string).split(',').filter(Boolean);
      const dataMap = await CampusService.getMiniById(ids);
      const items =
        typeof dataMap === 'object' && dataMap !== null
          ? Object.values(dataMap).filter(Boolean)
          : [];
      successResponse(res, items, 'Campuses retrieved successfully');
      return;
    }
    const authReq = req as AuthenticatedRequest;
    const organizationId =
      (req.query.organizationId as string) || authReq.auth?.organizationId || undefined;
    const result = await CampusService.listMini(organizationId);
    successResponse(res, result, 'Campuses retrieved successfully');
  });

  static getMiniById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const idOrIds = String(req.params.id);
    const isBatch = idOrIds.includes(',');

    if (isBatch) {
      const ids = idOrIds.split(',').filter(Boolean);
      const dataMap = await CampusService.getMiniById(ids);
      const items =
        typeof dataMap === 'object' && dataMap !== null
          ? Object.values(dataMap).filter(Boolean)
          : [];
      successResponse(res, items, 'Campuses retrieved successfully');
    } else {
      const data = await CampusService.getMiniById(idOrIds);
      if (!data) {
        throw new AppError('Campus not found', STATUS_CODES.NOT_FOUND);
      }
      successResponse(res, data, 'Campus retrieved successfully');
    }
  });

  static list = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const authReq = req as AuthenticatedRequest;
    const organizationId =
      (req.query.organizationId as string) || authReq.auth?.organizationId || undefined;
    const result = await CampusService.list(organizationId, req.query as any);
    successResponse(res, result, 'Campuses retrieved successfully');
  });

  static create = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const organizationId = req.body.organizationId || req.auth?.organizationId;
      if (!organizationId) {
        throw new AppError('Organization ID is required', STATUS_CODES.BAD_REQUEST);
      }
      const authorId = req.auth?.userId || req.body.createdBy;
      const result = await CampusService.create({
        organizationId,
        name: req.body.name,
        code: req.body.code,
        isMainCampus: req.body.isMainCampus,
        status: req.body.status,
        createdBy: authorId,
      });
      successResponse(res, result, 'Campus created successfully', STATUS_CODES.CREATED);
    },
  );

  static getById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const id = String(req.params.id);
    const result = await CampusService.getById(id);
    successResponse(res, result, 'Campus retrieved successfully');
  });

  static getStatus = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const id = String(req.params.id);
    const result = await CampusService.getStatus(id);
    successResponse(res, result, 'Campus status retrieved successfully');
  });

  static update = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const result = await CampusService.update(id, req.body, authorId);
      successResponse(res, result, 'Campus updated successfully');
    },
  );

  static updateSchedule = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const result = await CampusService.updateSchedule(id, req.body);
      successResponse(res, result, 'Schedule updated successfully');
    },
  );

  static setPrimaryCampus = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const result = await CampusService.setPrimaryCampus(id, authorId);
      successResponse(res, result, 'Primary campus updated successfully');
    },
  );

  static deleteCampus = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const result = await CampusService.deleteCampus(id, authorId);
      successResponse(res, result, 'Campus deleted successfully');
    },
  );

  static delete = CampusController.deleteCampus;
}
