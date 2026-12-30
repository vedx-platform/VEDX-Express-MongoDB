import { Router } from 'express';
import { AuthController } from './auth.controller.js';
import { validateBody } from '../../../../shared/middleware/validate.middleware.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import {
  authLimiter,
  otpVerificationLimiter,
} from '../../../../shared/middleware/rate-limiter.middleware.js';
import {
  completeRegistrationSchema,
  getLoginAccountsSchema,
  loginPasswordSchema,
  selectMembershipSchema,
  changePasswordSchema,
  resetPasswordSchema,
} from './auth.schema.js';

const router = Router();

/* ==============================
   Registration Flow
============================== */
router.post(
  '/register/complete',
  otpVerificationLimiter,
  validateBody(completeRegistrationSchema),
  AuthController.completeRegistration,
);

/* ==============================
   Login Flow
============================== */
router.post(
  '/login/accounts',
  otpVerificationLimiter,
  validateBody(getLoginAccountsSchema),
  AuthController.getLoginAccounts,
);

router.post(
  '/login/password',
  authLimiter,
  validateBody(loginPasswordSchema),
  AuthController.loginWithPassword,
);

/* ==============================
   Membership Selection
============================== */
router.post(
  '/membership/switch',
  authenticate,
  validateBody(selectMembershipSchema),
  AuthController.switchMembership,
);

/* ==============================
   Password Management
============================== */
router.post(
  '/password/change',
  authenticate,
  authLimiter,
  validateBody(changePasswordSchema),
  AuthController.changePassword,
);

router.post(
  '/password/reset',
  otpVerificationLimiter,
  validateBody(resetPasswordSchema),
  AuthController.resetPassword,
);

/* ==============================
   Status Check (Protected)
============================== */
router.get('/me', authenticate, AuthController.getMe);

export const authRoutes = router;
