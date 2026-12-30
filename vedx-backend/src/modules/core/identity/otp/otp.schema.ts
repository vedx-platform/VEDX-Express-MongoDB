import { z } from 'zod';
import { OtpPurpose } from './otp.constants.js';

const phoneRegex = /^[6-9]\d{9}$/;
const otpRegex = /^\d{6}$/;

export const sendOtpSchema = z.object({
  phone: z.string().regex(phoneRegex, 'Phone number must be a valid 10-digit Indian number'),
  purpose: z.enum(OtpPurpose, { message: 'Invalid OTP purpose' }),
});

export const verifyOtpSchema = z.object({
  phone: z.string().regex(phoneRegex, 'Phone number must be a valid 10-digit Indian number'),
  purpose: z.enum(OtpPurpose, { message: 'Invalid OTP purpose' }),
  otp: z.string().regex(otpRegex, 'OTP must be a 6-digit number'),
});

export const resendOtpSchema = z.object({
  phone: z.string().regex(phoneRegex, 'Phone number must be a valid 10-digit Indian number'),
  purpose: z.enum(OtpPurpose, { message: 'Invalid OTP purpose' }),
});

export type SendOtpInputBody = z.infer<typeof sendOtpSchema>;
export type VerifyOtpInputBody = z.infer<typeof verifyOtpSchema>;
export type ResendOtpInputBody = z.infer<typeof resendOtpSchema>;
