import { Router } from 'express';
import { MembershipController } from './membership.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { authorize, Permission } from '../../identity/permission/index.js';
import {
  validateQuery,
  validateBody,
  validateParams,
} from '../../../../shared/middleware/validate.middleware.js';
import {
  listSchema,
  listMiniSchema,
  createSchema,
  updateSchema,
  rejectSchema,
  suspendSchema,
  revokeSchema,
  deleteSchema,
  getByIdSchema,
  acceptInvitationSchema,
  rejectInvitationSchema,
} from './membership.schema.js';

const router = Router({ mergeParams: true });

router.use(authenticate);

// Organization Memberships List (Mini)
router.get(
  '/mini',
  authorize(Permission.MEMBERSHIP_READ),
  validateQuery(listMiniSchema),
  MembershipController.listMini,
);

router.get(
  '/mini/:id',
  authorize(Permission.MEMBERSHIP_READ),
  validateParams(getByIdSchema),
  MembershipController.getMiniById,
);

// User Self-Service: Invitations
router.get('/me/invitations', MembershipController.listPendingInvitations);

router.post(
  '/me/invitations/:id/accept',
  validateParams(getByIdSchema),
  validateBody(acceptInvitationSchema),
  MembershipController.acceptInvitation,
);

router.post(
  '/me/invitations/:id/reject',
  validateParams(getByIdSchema),
  validateBody(rejectInvitationSchema),
  MembershipController.rejectInvitation,
);

// User Membership Routes
router.get('/me/active', MembershipController.getMyActiveMemberships);

// Main Membership Routes
router
  .route('/')
  .get(authorize(Permission.MEMBERSHIP_READ), validateQuery(listSchema), MembershipController.list)
  .post(
    authorize(Permission.MEMBERSHIP_CREATE),
    validateBody(createSchema),
    MembershipController.create,
  );

// Individual Membership Routes
router.get(
  '/:id',
  authorize(Permission.MEMBERSHIP_READ),
  validateParams(getByIdSchema),
  MembershipController.getById,
);

router.patch(
  '/:id',
  authorize(Permission.MEMBERSHIP_UPDATE),
  validateParams(getByIdSchema),
  validateBody(updateSchema),
  MembershipController.update,
);

router.post(
  '/:id/activate',
  authorize(Permission.MEMBERSHIP_STATUS_UPDATE),
  validateParams(getByIdSchema),
  MembershipController.activate,
);

router.post(
  '/:id/reject',
  authorize(Permission.MEMBERSHIP_STATUS_UPDATE),
  validateParams(getByIdSchema),
  validateBody(rejectSchema),
  MembershipController.reject,
);

router.post(
  '/:id/suspend',
  authorize(Permission.MEMBERSHIP_STATUS_UPDATE),
  validateParams(getByIdSchema),
  validateBody(suspendSchema),
  MembershipController.suspend,
);

router.post(
  '/:id/revoke',
  authorize(Permission.MEMBERSHIP_STATUS_UPDATE),
  validateParams(getByIdSchema),
  validateBody(revokeSchema),
  MembershipController.revoke,
);

router.delete(
  '/:id',
  authorize(Permission.MEMBERSHIP_DELETE),
  validateParams(getByIdSchema),
  validateBody(deleteSchema),
  MembershipController.deleteMembership,
);

export const membershipRoutes = router;
