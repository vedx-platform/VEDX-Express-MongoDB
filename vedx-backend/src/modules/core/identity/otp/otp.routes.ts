import { Router } from 'express';
import { OtpController } from './otp.controller.js';
import { validateBody } from '../../../../shared/middleware/validate.middleware.js';
import { otpVerificationLimiter } from '../../../../shared/middleware/rate-limiter.middleware.js';
import { sendOtpSchema, verifyOtpSchema, resendOtpSchema } from './otp.schema.js';

const router = Router();

router.post('/send', otpVerificationLimiter, validateBody(sendOtpSchema), OtpController.sendOTP);

router.post(
  '/resend',
  otpVerificationLimiter,
  validateBody(resendOtpSchema),
  OtpController.resendOTP,
);

router.post(
  '/verify',
  otpVerificationLimiter,
  validateBody(verifyOtpSchema),
  OtpController.verifyOTP,
);

export const otpRoutes = router;
