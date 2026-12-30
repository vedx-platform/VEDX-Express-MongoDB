import { Router } from 'express';
import { UserController } from './user.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { authorize, Permission } from '../permission/index.js';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '../../../../shared/middleware/validate.middleware.js';
import { otpVerificationLimiter } from '../../../../shared/middleware/rate-limiter.middleware.js';
import {
  listSchema,
  updateSchema,
  updatePrivacySchema,
  blockSchema,
  suspendSchema,
  getByIdSchema,
  listMiniSchema,
  changeEmailSchema,
  changePhoneSchema,
  changeAadhaarSchema,
} from './user.schema.js';

const router = Router();

// All routes require authentication
router.use(authenticate);

// Listing endpoints
router.get('/mini', validateQuery(listMiniSchema), UserController.listMini);
router.get('/mini/:id', validateParams(getByIdSchema), UserController.getMiniById);
router.get('/', validateQuery(listSchema), UserController.list);

// Self-read shortcut (no :id param needed)
router.get('/me', UserController.getMe);

// Profile endpoints
router.get(
  '/:id',
  authorize(Permission.USER_READ),
  validateParams(getByIdSchema),
  UserController.getById,
);

// User update endpoints
router.patch(
  '/:id',
  authorize(Permission.USER_UPDATE),
  validateParams(getByIdSchema),
  validateBody(updateSchema),
  UserController.update,
);

router.patch(
  '/:id/privacy',
  authorize(Permission.USER_PRIVACY_UPDATE),
  validateParams(getByIdSchema),
  validateBody(updatePrivacySchema),
  UserController.updatePrivacy,
);

// User management endpoints
router.delete(
  '/:id',
  authorize(Permission.USER_DELETE),
  validateParams(getByIdSchema),
  UserController.deleteUser,
);

router.post(
  '/:id/restore',
  authorize(Permission.USER_RESTORE),
  validateParams(getByIdSchema),
  UserController.restore,
);

router.post(
  '/:id/block',
  authorize(Permission.USER_BLOCK),
  validateParams(getByIdSchema),
  validateBody(blockSchema),
  UserController.block,
);

router.post(
  '/:id/unblock',
  authorize(Permission.USER_BLOCK),
  validateParams(getByIdSchema),
  UserController.unblock,
);

router.post(
  '/:id/suspend',
  authorize(Permission.USER_SUSPEND),
  validateParams(getByIdSchema),
  validateBody(suspendSchema),
  UserController.suspend,
);

router.post(
  '/:id/activate',
  authorize(Permission.USER_ACTIVATE),
  validateParams(getByIdSchema),
  UserController.activate,
);

// Sensitive profile details changes (Direct OTP challenge verification)
router.post(
  '/:id/email/change',
  otpVerificationLimiter,
  validateParams(getByIdSchema),
  validateBody(changeEmailSchema),
  UserController.changeEmail,
);

router.post(
  '/:id/phone/change',
  otpVerificationLimiter,
  validateParams(getByIdSchema),
  validateBody(changePhoneSchema),
  UserController.changePhone,
);

router.post(
  '/:id/aadhaar/change',
  otpVerificationLimiter,
  validateParams(getByIdSchema),
  validateBody(changeAadhaarSchema),
  UserController.changeAadhaar,
);

export const userRoutes = router;
