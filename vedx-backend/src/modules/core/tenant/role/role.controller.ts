import type { Response } from 'express';
import { RoleService } from './role.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { AuthenticatedRequest } from '../../../../shared/types/express.js';
import type { CreateRoleInputBody, UpdateRoleInputBody, ListRoleQuery } from './role.schema.js';
import { AppError } from '../../../../shared/errors/app-error.js';

export class RoleController {
  static list = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const query = req.query as unknown as ListRoleQuery;
      const organizationId = query.organizationId || req.auth?.organizationId || undefined;
      const result = await RoleService.list({ ...query, organizationId });
      successResponse(res, result, 'Roles retrieved successfully');
    },
  );

  static listMini = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const organizationId =
        (req.query.organizationId as string) || req.auth?.organizationId || undefined;
      const result = await RoleService.listMini(organizationId);
      successResponse(res, result, 'Roles retrieved successfully');
    },
  );

  static getMiniById = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const idOrIds = String(req.params.id);
      const isBatch = idOrIds.includes(',');

      if (isBatch) {
        const ids = idOrIds.split(',').filter(Boolean);
        const dataMap = await RoleService.getMiniById(ids);
        const items =
          typeof dataMap === 'object' && dataMap !== null
            ? Object.values(dataMap).filter(Boolean)
            : [];
        successResponse(res, items, 'Roles retrieved successfully');
      } else {
        const data = await RoleService.getMiniById(idOrIds);
        if (!data) {
          throw new AppError('Role not found', STATUS_CODES.NOT_FOUND);
        }
        successResponse(res, data, 'Role retrieved successfully');
      }
    },
  );

  static create = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const body = req.body as CreateRoleInputBody;
      const authorId = req.auth?.userId;
      const organizationId = body.organizationId || req.auth?.organizationId;
      if (!organizationId) {
        throw new AppError('Organization ID is required', STATUS_CODES.BAD_REQUEST);
      }
      const result = await RoleService.create({
        organizationId,
        campusId: body.campusId,
        name: body.name,
        code: body.code,
        description: body.description,
        attendanceRequired: body.attendanceRequired ?? false,
        permissionsBitmask: body.permissionsBitmask || body.permissions,
        createdBy: authorId,
      });
      successResponse(res, result, 'Role created successfully', STATUS_CODES.CREATED);
    },
  );

  static getById = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const result = await RoleService.getById(id);
      successResponse(res, result, 'Role retrieved successfully');
    },
  );

  static update = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const body = req.body as UpdateRoleInputBody;
      const result = await RoleService.update(id, body, authorId);
      successResponse(res, result, 'Role updated successfully');
    },
  );

  static deleteRole = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const result = await RoleService.deleteRole(id, authorId);
      successResponse(res, result, 'Role deleted successfully');
    },
  );

  static delete = RoleController.deleteRole;
}
