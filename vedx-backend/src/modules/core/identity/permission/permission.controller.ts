import { Request, Response } from 'express';
import { PermissionService } from './permission.service.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { AuthenticatedRequest } from '../../../../shared/types/express.js';
import asyncHandlerUtil from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { checkAccess, validatePermissionScope } from './permission.guard.js';
import { Permission, PermissionCategory } from './permission.constants.js';
import { resolve } from './permission.engine.js';
import {
  UserService,
  UserRepository,
  identityEventEmitter,
  IDENTITY_EVENTS,
} from '../user/index.js';
import { PermissionRepository } from './permission.repository.js';
import { MembershipService } from '../../tenant/membership/index.js';

export class PermissionController {
  // ==========================================
  // ─── CHECK PERMISSION ─────────────────────
  // ==========================================
  static check = asyncHandlerUtil(async (req: Request, res: Response) => {
    const result = PermissionService.checkPermission(req.body);
    return successResponse(res, result, 'Permission evaluation completed', STATUS_CODES.OK);
  });

  // ==========================================
  // ─── USER PERMISSIONS ─────────────────────
  // ==========================================
  static getUserPermissions = asyncHandlerUtil(async (req: AuthenticatedRequest, res: Response) => {
    const id = String(req.params.id);
    const userPerms = await PermissionService.getUserPermissions(id);

    const isOwner = req.auth.userId === id;
    const isSuperAdmin = req.auth.isAdmin;
    let hasAdminPermission = isSuperAdmin;
    if (!hasAdminPermission) {
      const { allowed } = resolve(req.auth.permissions, Permission.USER_PERMISSION_UPDATE);
      hasAdminPermission = allowed;
    }

    if (!isOwner && !hasAdminPermission) {
      throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
    }

    return successResponse(res, userPerms, 'User permissions retrieved successfully');
  });

  // ==========================================
  // ─── GLOBAL PERMISSIONS ───────────────────
  // ==========================================
  static getGlobalPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);
      const isOwner = req.auth.userId === id;
      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!hasAdminPermission) {
        const { allowed } = resolve(req.auth.permissions, Permission.USER_PERMISSION_UPDATE);
        hasAdminPermission = allowed;
      }

      if (!isOwner && !hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      const result = await PermissionService.getGlobalPermissions(id);
      return successResponse(res, result, 'Global permissions retrieved successfully');
    },
  );

  static setGlobalPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);
      const { permissions } = req.body;

      if (permissions === undefined) {
        throw new AppError('Permissions mask is required', STATUS_CODES.BAD_REQUEST);
      }

      const user = await UserRepository.findById(id);
      if (!user) {
        throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
      }

      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!hasAdminPermission) {
        const { allowed } = resolve(req.auth.permissions, Permission.USER_PERMISSION_UPDATE);
        hasAdminPermission = allowed;
      }

      if (!hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      const validation = validatePermissionScope(
        permissions,
        req.auth.permissions,
        req.auth.isAdmin,
        PermissionCategory.USER,
      );

      if (!validation.valid) {
        throw new AppError(
          'You cannot assign permissions that exceed your own scope',
          STATUS_CODES.FORBIDDEN,
          true,
          { invalidPermissions: validation.errorPermissionsMask.toString() },
        );
      }

      await PermissionService.setGlobalPermissions(id, permissions);

      identityEventEmitter.emit(IDENTITY_EVENTS.USER_PERMISSIONS_CHANGED, {
        userId: id,
        permissions,
      });

      await UserService.invalidateUser(id);

      return successResponse(res, null, 'Global permissions updated successfully');
    },
  );

  // ==========================================
  // ─── ORGANIZATION PERMISSIONS ─────────────
  // ==========================================
  static getOrganizationPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);
      const organizationId = String(req.params.organizationId);

      const isOwner = req.auth.userId === id;
      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!hasAdminPermission) {
        const { allowed, scope } = resolve(
          req.auth.permissions,
          Permission.ORGANIZATION_PERMISSION_UPDATE,
        );
        if (allowed) {
          req.permission = { allowed, scope, bit: Permission.ORGANIZATION_PERMISSION_UPDATE };
          hasAdminPermission = checkAccess(req, { organizationId });
        }
      }

      if (!isOwner && !hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      const result = await PermissionService.getOrganizationPermissions(id, organizationId);
      return successResponse(res, result, 'Organization permissions retrieved successfully');
    },
  );

  static setOrganizationPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);
      const organizationId = String(req.params.organizationId);
      const { permissions } = req.body;

      if (permissions === undefined) {
        throw new AppError('Permissions mask is required', STATUS_CODES.BAD_REQUEST);
      }

      const user = await UserRepository.findById(id);
      if (!user) {
        throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
      }

      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!hasAdminPermission) {
        const { allowed, scope } = resolve(
          req.auth.permissions,
          Permission.ORGANIZATION_PERMISSION_UPDATE,
        );
        if (allowed) {
          req.permission = { allowed, scope, bit: Permission.ORGANIZATION_PERMISSION_UPDATE };
          hasAdminPermission = checkAccess(req, { organizationId });
        }
      }

      if (!hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      const validation = validatePermissionScope(
        permissions,
        req.auth.permissions,
        req.auth.isAdmin,
        PermissionCategory.MEMBERSHIP,
      );

      if (!validation.valid) {
        throw new AppError(
          'You cannot assign permissions that exceed your own scope',
          STATUS_CODES.FORBIDDEN,
          true,
          { invalidPermissions: validation.errorPermissionsMask.toString() },
        );
      }

      await PermissionService.setOrganizationPermissions(id, organizationId, permissions);

      return successResponse(res, null, 'Organization permissions updated successfully');
    },
  );

  static removeOrganizationPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);
      const organizationId = String(req.params.organizationId);

      const user = await UserRepository.findById(id);
      if (!user) {
        throw new AppError('User not found', STATUS_CODES.NOT_FOUND);
      }

      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!hasAdminPermission) {
        const { allowed, scope } = resolve(
          req.auth.permissions,
          Permission.ORGANIZATION_FEATURES_UPDATE,
        );
        if (allowed) {
          req.permission = { allowed, scope, bit: Permission.ORGANIZATION_FEATURES_UPDATE };
          hasAdminPermission = checkAccess(req, { organizationId });
        }
      }

      if (!hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      await PermissionService.removeOrganizationPermissions(id, organizationId);

      return successResponse(res, null, 'Organization permissions removed successfully');
    },
  );

  // ==========================================
  // ─── MEMBERSHIP PERMISSIONS ───────────────
  // ==========================================
  static getMembershipPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);
      const membership = await PermissionRepository.findMembershipById(id);

      if (!membership) {
        throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
      }

      const isSelf = req.auth.membershipId === id;
      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!isSelf && !hasAdminPermission) {
        const { allowed, scope } = resolve(
          req.auth.permissions,
          Permission.MEMBERSHIP_PERMISSION_UPDATE,
        );
        if (allowed) {
          req.permission = {
            allowed,
            scope,
            bit: Permission.MEMBERSHIP_PERMISSION_UPDATE,
          };

          const accessResource = {
            id: membership.id,
            userId: membership.userId,
            organizationId: membership.organizationId,
            campusId: membership.campusId,
          };

          hasAdminPermission = checkAccess(req, accessResource);
        }
      }

      if (!isSelf && !hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      const result = await PermissionService.getMembershipPermissions(membership.userId, id);
      return successResponse(res, result, 'Membership permissions retrieved successfully');
    },
  );

  static setMembershipPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);
      const { permissions } = req.body as { permissions: string };

      if (permissions === undefined) {
        throw new AppError('Permissions mask is required', STATUS_CODES.BAD_REQUEST);
      }

      const membership = await PermissionRepository.findMembershipById(id);

      if (!membership) {
        throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
      }

      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!hasAdminPermission) {
        const { allowed, scope } = resolve(
          req.auth.permissions,
          Permission.MEMBERSHIP_PERMISSION_UPDATE,
        );
        if (allowed) {
          req.permission = {
            allowed,
            scope,
            bit: Permission.MEMBERSHIP_PERMISSION_UPDATE,
          };

          const accessResource = {
            id: membership.id,
            userId: membership.userId,
            organizationId: membership.organizationId,
            campusId: membership.campusId,
          };

          hasAdminPermission = checkAccess(req, accessResource);
        }
      }

      if (!hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      const validation = validatePermissionScope(
        permissions,
        req.auth.permissions,
        req.auth.isAdmin,
        PermissionCategory.MEMBERSHIP,
      );

      if (!validation.valid) {
        throw new AppError(
          'You cannot assign permissions that exceed your own scope',
          STATUS_CODES.FORBIDDEN,
          true,
          { invalidPermissions: validation.errorPermissionsMask.toString() },
        );
      }

      await PermissionService.setMembershipPermissions(id, permissions);

      await MembershipService.invalidate(id);

      return successResponse(res, { permissions }, 'Membership permissions updated successfully');
    },
  );

  static removeMembershipPermissions = asyncHandlerUtil(
    async (req: AuthenticatedRequest, res: Response) => {
      const id = String(req.params.id);

      const membership = await PermissionRepository.findMembershipById(id);

      if (!membership) {
        throw new AppError('Membership not found', STATUS_CODES.NOT_FOUND);
      }

      const isSuperAdmin = req.auth.isAdmin;
      let hasAdminPermission = isSuperAdmin;
      if (!hasAdminPermission) {
        const { allowed, scope } = resolve(
          req.auth.permissions,
          Permission.MEMBERSHIP_PERMISSION_UPDATE,
        );
        if (allowed) {
          req.permission = {
            allowed,
            scope,
            bit: Permission.MEMBERSHIP_PERMISSION_UPDATE,
          };

          const accessResource = {
            id: membership.id,
            userId: membership.userId,
            organizationId: membership.organizationId,
            campusId: membership.campusId,
          };

          hasAdminPermission = checkAccess(req, accessResource);
        }
      }

      if (!hasAdminPermission) {
        throw new AppError('Access denied', STATUS_CODES.FORBIDDEN);
      }

      await PermissionService.removeMembershipPermissions(id);

      await MembershipService.invalidate(id);

      return successResponse(res, null, 'Custom permissions removed successfully');
    },
  );
}

export default PermissionController;
