import type { Request, Response } from 'express';
import type { AuthenticatedRequest } from '../../../../shared/types/express.js';
import { OrganizationService } from './organization.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { OrganizationQueryDto, OrganizationMiniQueryDto } from './organization.dto.js';

export class OrganizationController {
  static listMini = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const query = req.query as unknown as OrganizationMiniQueryDto;
    const result = await OrganizationService.listMini(query);
    successResponse(res, result, 'Organizations retrieved successfully', STATUS_CODES.OK);
  });

  static getMiniById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const idOrIds = String(req.params.id);
    const isBatch = idOrIds.includes(',');

    if (isBatch) {
      const ids = idOrIds.split(',').filter(Boolean);
      const dataMap = await OrganizationService.getMiniById(ids);
      const items =
        typeof dataMap === 'object' && dataMap !== null
          ? Object.values(dataMap).filter(Boolean)
          : [];
      successResponse(res, items, 'Organizations retrieved successfully', STATUS_CODES.OK);
    } else {
      const data = await OrganizationService.getMiniById(idOrIds);
      if (!data) {
        throw new AppError('Organization not found', STATUS_CODES.NOT_FOUND);
      }
      successResponse(res, data, 'Organization retrieved successfully', STATUS_CODES.OK);
    }
  });

  static list = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const query = req.query as unknown as OrganizationQueryDto;
    const result = await OrganizationService.list(query);
    successResponse(res, result, 'Organizations retrieved successfully', STATUS_CODES.OK);
  });

  static getById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const organization = await OrganizationService.getById(String(req.params.id));
    successResponse(res, organization, 'Organization retrieved successfully', STATUS_CODES.OK);
  });

  static create = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const authorId = req.auth?.userId || req.body.createdBy;
      const result = await OrganizationService.create({
        name: req.body.name,
        code: req.body.code,
        type: req.body.type,
        deliveryMode: req.body.deliveryMode,
        tagline: req.body.tagline,
        description: req.body.description,
        logoId: req.body.logoId,
        establishedAt: req.body.establishedAt,
        createdBy: authorId,
      });
      successResponse(res, result, 'Organization created successfully', STATUS_CODES.CREATED);
    },
  );

  static update = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const updated = await OrganizationService.update(id, req.body, authorId);
      successResponse(res, updated, 'Organization updated successfully', STATUS_CODES.OK);
    },
  );

  static verify = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const { verified } = req.body;
      const authorId = req.auth?.userId;
      const result = await OrganizationService.verify(id, verified, authorId);
      successResponse(
        res,
        result,
        verified ? 'Organization verified successfully' : 'Verification rejected',
        STATUS_CODES.OK,
      );
    },
  );

  static suspend = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const result = await OrganizationService.suspend(id, authorId);
      successResponse(res, result, 'Organization suspended successfully', STATUS_CODES.OK);
    },
  );

  static activate = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const result = await OrganizationService.activate(id, authorId);
      successResponse(res, result, 'Organization activated successfully', STATUS_CODES.OK);
    },
  );

  static deleteOrganization = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const result = await OrganizationService.delete(id, authorId);
      successResponse(
        res,
        result,
        result.message || 'Organization deleted successfully',
        STATUS_CODES.OK,
      );
    },
  );

  static delete = OrganizationController.deleteOrganization;
}
