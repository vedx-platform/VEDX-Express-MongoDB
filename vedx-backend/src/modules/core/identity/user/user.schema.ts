import { z } from 'zod';
import { baseQuerySchema } from '../../../../shared/schemas/base-query.schema.js';
import { Gender, UserStatus, BloodGroup } from './user.constants.js';

export const getByIdSchema = z.object({
  id: z.string().min(1, 'ID is required'),
});

export const userIdParamSchema = getByIdSchema;

export const listMiniSchema = z.object({
  search: z.string().optional(),
  limit: z.string().or(z.number()).optional(),
  isVerified: z.string().or(z.boolean()).optional(),
  status: z.enum(UserStatus).optional(),
  ids: z.string().optional(),
});

export const USER_SORT_FIELDS = ['createdAt', 'updatedAt', 'name', 'username'] as const;

export const listSchema = baseQuerySchema.extend({
  status: z.enum(UserStatus).optional(),
  isVerified: z.string().or(z.boolean()).optional(),
  gender: z.enum(Gender).optional(),
  isPrivate: z.string().or(z.boolean()).optional(),
  state: z.string().optional(),
  district: z.string().optional(),
  bloodGroup: z.enum(BloodGroup).optional(),
  minAge: z.string().or(z.number()).optional(),
  maxAge: z.string().or(z.number()).optional(),
});

export const listUsersQuerySchema = listSchema;

export const updateSchema = z.object({
  name: z.string().min(2).max(100).optional(),
  avatarId: z.string().nullable().optional(),
  gender: z.enum(Gender).optional(),
  dob: z.string().or(z.date()).optional(),
  bio: z.string().max(200).nullable().optional(),
  isPrivate: z.boolean().optional(),
  personal: z.object({}).passthrough().optional(),
  family: z.object({}).passthrough().optional(),
  emergency: z.object({}).passthrough().optional(),
  address: z.object({}).passthrough().optional(),
  education: z.array(z.any()).optional(),
  skills: z.array(z.string()).optional(),
});

export const updateUserSchema = updateSchema;

export const updatePrivacySchema = z.object({
  isPrivate: z.boolean(),
});

export const blockSchema = z.object({
  reason: z.string().min(1, 'Reason is required'),
});

export const suspendSchema = z.object({
  reason: z.string().min(1, 'Reason is required'),
  duration: z.string().regex(/^\d+[dhms]$/, 'Duration must be in format like 7d, 12h, 30m, 45s'),
});

export const changeEmailSchema = z.object({
  challengeToken: z.string().min(1, 'Challenge token is required'),
  newEmail: z.string().email('Invalid email address'),
});

export const changePhoneSchema = z.object({
  challengeToken: z.string().min(1, 'Challenge token is required'),
  newPhone: z.string().regex(/^[6-9]\d{9}$/, 'Must be a valid 10-digit Indian phone number'),
});

export const changeAadhaarSchema = z.object({
  challengeToken: z.string().min(1, 'Challenge token is required'),
  newAadhaar: z.string().regex(/^\d{12}$/, 'Aadhaar must be a valid 12-digit number'),
});

export type ListUserQuery = z.infer<typeof listSchema>;
export type ListUserMiniQuery = z.infer<typeof listMiniSchema>;
export type UpdateUserInputBody = z.infer<typeof updateSchema>;
export type UpdateUserPrivacyInputBody = z.infer<typeof updatePrivacySchema>;
