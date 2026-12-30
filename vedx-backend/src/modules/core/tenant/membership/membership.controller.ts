import type { Response } from 'express';
import { MembershipService } from './membership.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { AuthenticatedRequest } from '../../../../shared/types/express.js';
import type {
  CreateMembershipInputBody,
  UpdateMembershipInputBody,
  ListMembershipQuery,
  ListMembershipMiniQuery,
} from './membership.schema.js';

const getTargetOrganizationId = (
  req: AuthenticatedRequest,
  bodyOrQuery: 'body' | 'query' = 'query',
): string => {
  const authOrganizationId = req.auth?.organizationId;
  const isAdmin = req.auth?.isAdmin;
  let organizationId = authOrganizationId || undefined;

  if (isAdmin) {
    const payload = bodyOrQuery === 'body' ? (req.body as any) : req.query;
    if (payload?.organizationId) {
      organizationId = String(payload.organizationId);
    }
  }

  if (!organizationId) {
    throw new AppError('Organization ID is required', STATUS_CODES.BAD_REQUEST);
  }
  return organizationId;
};

export class MembershipController {
  static getMyActiveMemberships = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const userId = req.auth?.userId;
      if (!userId) throw new AppError('Unauthorized', STATUS_CODES.UNAUTHORIZED);
      const result = await MembershipService.getMyActiveMemberships(userId);
      successResponse(res, result, 'Active memberships retrieved successfully');
    },
  );

  static listPendingInvitations = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const userId = req.auth?.userId;
      if (!userId) throw new AppError('Unauthorized', STATUS_CODES.UNAUTHORIZED);
      const result = await MembershipService.listPendingInvitations(userId);
      successResponse(res, result, 'Pending invitations retrieved successfully');
    },
  );

  static acceptInvitation = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const userId = req.auth?.userId;
      if (!userId) throw new AppError('Unauthorized', STATUS_CODES.UNAUTHORIZED);
      const result = await MembershipService.acceptInvitation(id, userId);
      successResponse(res, result, 'Invitation accepted. Awaiting organization review.');
    },
  );

  static rejectInvitation = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const userId = req.auth?.userId;
      if (!userId) throw new AppError('Unauthorized', STATUS_CODES.UNAUTHORIZED);
      const { reason } = req.body as { reason?: string };
      const result = await MembershipService.rejectInvitation(id, userId, reason);
      successResponse(res, result, 'Invitation rejected.');
    },
  );

  static list = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const organizationId = getTargetOrganizationId(req, 'query');
      const query = req.query as unknown as ListMembershipQuery;
      const result = await MembershipService.list({ ...query, organizationId });
      successResponse(res, result, 'Memberships retrieved successfully');
    },
  );

  static create = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const body = req.body as CreateMembershipInputBody;
      const organizationId = getTargetOrganizationId(req, 'body');
      const authorId = req.auth?.userId;
      const result = await MembershipService.create({
        userId: body.userId,
        organizationId,
        campusId: body.campusId,
        roleId: body.roleId,
        roleType: body.roleType,
        employmentType: body.employmentType,
        joiningDate: body.joiningDate,
        createdBy: authorId,
      });
      successResponse(res, result, 'Membership created successfully', STATUS_CODES.CREATED);
    },
  );

  static getById = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const membership = await MembershipService.getById(id);
      successResponse(res, membership, 'Membership retrieved successfully');
    },
  );

  static update = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const body = req.body as UpdateMembershipInputBody;
      const result = await MembershipService.update(id, body, authorId);
      successResponse(res, result, 'Membership updated successfully');
    },
  );

  static activate = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const result = await MembershipService.activate(id);
      successResponse(res, result, 'Membership activated successfully');
    },
  );

  static reject = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const { reason } = req.body as { reason?: string };
      const result = await MembershipService.reject(id, reason);
      successResponse(res, result, 'Membership rejected successfully');
    },
  );

  static suspend = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const { reason } = req.body as { reason: string };
      const result = await MembershipService.suspend(id, reason);
      successResponse(res, result, 'Membership suspended successfully');
    },
  );

  static revoke = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const { reason } = req.body as { reason: string };
      const result = await MembershipService.revoke(id, reason);
      successResponse(res, result, 'Membership revoked successfully');
    },
  );

  static updateRole = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const { roleId, reason } = req.body as { roleId: string; reason?: string };
      const result = await MembershipService.updateRole(id, roleId, reason);
      successResponse(res, result, 'Role updated successfully');
    },
  );

  static listByCampus = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const campusId = String(req.params.campusId);
      const result = await MembershipService.listByCampus(campusId);
      successResponse(res, result, 'Campus memberships retrieved successfully');
    },
  );

  static listMini = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const query = req.query as unknown as ListMembershipMiniQuery;
      const organizationId = query.organizationId || req.auth?.organizationId || undefined;
      const result = await MembershipService.listMini(organizationId);
      successResponse(res, result, 'Memberships retrieved successfully');
    },
  );

  static getMiniById = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const idOrIds = String(req.params.id);
      const isBatch = idOrIds.includes(',');

      if (isBatch) {
        const ids = idOrIds.split(',').filter(Boolean);
        const dataMap = await MembershipService.getMiniById(ids);
        const items =
          typeof dataMap === 'object' && dataMap !== null
            ? Object.values(dataMap).filter(Boolean)
            : [];
        successResponse(res, items, 'Memberships retrieved successfully');
      } else {
        const data = await MembershipService.getMiniById(idOrIds);
        if (!data) {
          throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
        }
        successResponse(res, data, 'Membership retrieved successfully');
      }
    },
  );

  static deleteMembership = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response): Promise<void> => {
      const id = String(req.params.id);
      const authorId = req.auth?.userId;
      const { reason } = req.body as { reason?: string };
      const result = await MembershipService.deleteMembership(id, authorId, reason);
      successResponse(res, result, 'Membership deleted successfully');
    },
  );

  static delete = MembershipController.deleteMembership;
}
