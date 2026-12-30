import type { Request, Response } from 'express';
import { PeriodService } from './period.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';

export class PeriodController {
  static list = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const query = req.query as any;
    const organizationId = query.organizationId || (req as any).auth?.organizationId;
    const result = await PeriodService.list({ ...query, organizationId });
    successResponse(res, result, 'Academic periods retrieved successfully', STATUS_CODES.OK);
  });

  static getById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const p = await PeriodService.getById(req.params.id as string);
    successResponse(res, p, 'Academic period retrieved successfully', STATUS_CODES.OK);
  });

  static getByOrganizationId = asyncHandlerUtil(
    async (req: Request, res: Response): Promise<void> => {
      const organizationId = (req.params.organizationId || req.query.organizationId) as string;
      const list = await PeriodService.getByOrganizationId(organizationId);
      successResponse(res, list, 'Academic periods retrieved successfully', STATUS_CODES.OK);
    },
  );

  static create = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const result = await PeriodService.create({
      ...req.body,
      createdBy: (req as any).auth?.userId,
    });
    successResponse(res, result, 'Academic period created successfully', STATUS_CODES.CREATED);
  });

  static update = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const updated = await PeriodService.update(req.params.id as string, {
      ...req.body,
      updatedBy: (req as any).auth?.userId,
    });
    successResponse(res, updated, 'Academic period updated successfully', STATUS_CODES.OK);
  });

  static delete = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    await PeriodService.delete(req.params.id as string, (req as any).auth?.userId);
    successResponse(res, null, 'Academic period deleted successfully', STATUS_CODES.OK);
  });
}
