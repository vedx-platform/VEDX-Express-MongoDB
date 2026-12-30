import { z } from 'zod';
import { Gender } from '../user/index.js';

const aadhaarRegex = /^\d{12}$/;

export const completeRegistrationSchema = z.object({
  challengeToken: z.string().min(1, 'Challenge token is required'),
  aadhaar: z.string().regex(aadhaarRegex, 'Aadhaar must be a valid 12-digit number'),
  name: z.string().min(2).max(100).trim(),
  password: z.string().min(8, 'Password must be at least 8 characters long').max(64),
  gender: z.enum(Gender).or(z.string()),
  dob: z.string().or(z.date()),
});

export const getLoginAccountsSchema = z.object({
  challengeToken: z.string().min(1, 'Challenge token is required'),
});

export const loginPasswordSchema = z.object({
  username: z.string().min(1, 'Username is required'),
  password: z.string().min(8, 'Password must be at least 8 characters long').max(64),
  challengeToken: z.string().optional(),
  deviceId: z.string().optional(),
  deviceName: z.string().optional(),
});

export const selectMembershipSchema = z.object({
  membershipId: z.string().min(1, 'Membership ID is required'),
});

export const changePasswordSchema = z.object({
  oldPassword: z.string().min(8, 'Old password must be at least 8 characters long').max(64),
  newPassword: z.string().min(8, 'New password must be at least 8 characters long').max(64),
});

export const resetPasswordSchema = z.object({
  challengeToken: z.string().min(1, 'Challenge token is required'),
  newPassword: z.string().min(8, 'New password must be at least 8 characters long').max(64),
  aadhaar: z.string().regex(aadhaarRegex, 'Aadhaar must be a valid 12-digit number').optional(),
});

export type CompleteRegistrationInputBody = z.infer<typeof completeRegistrationSchema>;
export type GetLoginAccountsInputBody = z.infer<typeof getLoginAccountsSchema>;
export type LoginPasswordInputBody = z.infer<typeof loginPasswordSchema>;
export type SelectMembershipInputBody = z.infer<typeof selectMembershipSchema>;
export type ChangePasswordInputBody = z.infer<typeof changePasswordSchema>;
export type ResetPasswordInputBody = z.infer<typeof resetPasswordSchema>;
