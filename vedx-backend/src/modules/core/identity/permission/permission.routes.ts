import { Router } from 'express';
import { PermissionController } from './permission.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { validateBody, validateParams } from '../../../../shared/middleware/validate.middleware.js';
import { authorize } from './permission.middleware.js';
import { Permission } from './permission.constants.js';
import {
  checkPermissionSchema,
  getPermissionSchema,
  setGlobalPermissionsSchema,
  organizationPermissionsParamsSchema,
  setOrganizationPermissionsSchema,
  membershipPermissionsParamsSchema,
  setMembershipPermissionsSchema,
} from './permission.schema.js';

const router = Router();

// ── Check Permission (Public or Token Authenticated) ─────────────────────────
router.post('/check', validateBody(checkPermissionSchema), PermissionController.check);

// ── Protected Permission Routes ──────────────────────────────────────────────
router.use(authenticate);

// ── User Permission Routes ───────────────────────────────────────────────────
router.get('/:id', validateParams(getPermissionSchema), PermissionController.getUserPermissions);
router.get(
  '/:id/global',
  validateParams(getPermissionSchema),
  PermissionController.getGlobalPermissions,
);
router.patch(
  '/:id/global',
  authorize(Permission.USER_PERMISSION_UPDATE),
  validateParams(getPermissionSchema),
  validateBody(setGlobalPermissionsSchema),
  PermissionController.setGlobalPermissions,
);

router.get(
  '/:id/organizations/:organizationId',
  validateParams(organizationPermissionsParamsSchema),
  PermissionController.getOrganizationPermissions,
);
router.put(
  '/:id/organizations/:organizationId',
  authorize(Permission.ORGANIZATION_PERMISSION_UPDATE),
  validateParams(organizationPermissionsParamsSchema),
  validateBody(setOrganizationPermissionsSchema),
  PermissionController.setOrganizationPermissions,
);
router.delete(
  '/:id/organizations/:organizationId',
  authorize(Permission.ORGANIZATION_FEATURES_UPDATE),
  validateParams(organizationPermissionsParamsSchema),
  PermissionController.removeOrganizationPermissions,
);

// ── Membership Permission Routes ─────────────────────────────────────────────
router.get(
  '/memberships/:id',
  validateParams(membershipPermissionsParamsSchema),
  PermissionController.getMembershipPermissions,
);
router.patch(
  '/memberships/:id',
  authorize(Permission.MEMBERSHIP_PERMISSION_UPDATE),
  validateParams(membershipPermissionsParamsSchema),
  validateBody(setMembershipPermissionsSchema),
  PermissionController.setMembershipPermissions,
);
router.delete(
  '/memberships/:id',
  authorize(Permission.MEMBERSHIP_PERMISSION_UPDATE),
  validateParams(membershipPermissionsParamsSchema),
  PermissionController.removeMembershipPermissions,
);

export const permissionRoutes = router;
