import { z } from 'zod';
import { baseQuerySchema } from '../../../../shared/schemas/base-query.schema.js';
import { Role } from './role.constants.js';

export const getByIdSchema = z.object({
  id: z.string().min(1, 'ID is required'),
});

export const roleIdParamSchema = getByIdSchema;

export const ROLE_SORT_FIELDS = ['createdAt', 'updatedAt', 'name'] as const;

export const listSchema = baseQuerySchema.extend({
  category: z.string().optional(),
  organizationId: z.string().optional(),
  campusId: z.string().optional(),
});

export const listMiniSchema = z.object({
  organizationId: z.string().optional(),
  campusId: z.string().optional(),
  search: z.string().optional(),
  ids: z.string().optional(),
});

export const createRoleSchema = z.object({
  name: z.string().min(2).max(50),
  code: z.string().min(2).max(50).optional(),
  category: z.enum(Role).or(z.string()).optional(),
  description: z.string().max(200).optional(),
  permissions: z.string().optional(),
  permissionsBitmask: z.string().optional(),
  attendanceRequired: z.boolean().optional(),
  organizationId: z.string().min(1, 'Organization ID is required'),
  campusId: z.string().min(1, 'Campus ID is required'),
});

export const createSchema = createRoleSchema;

export const updateRoleSchema = createRoleSchema.partial().extend({
  updateExistingMemberships: z.boolean().optional(),
});
export const updateSchema = updateRoleSchema;

export const deleteSchema = z
  .object({
    reason: z.string().optional(),
  })
  .optional();

export type CreateRoleInputBody = z.infer<typeof createRoleSchema>;
export type UpdateRoleInputBody = z.infer<typeof updateRoleSchema>;
export type ListRoleQuery = z.infer<typeof listSchema>;
export type ListRoleMiniQuery = z.infer<typeof listMiniSchema>;
export type GetRoleParams = z.infer<typeof getByIdSchema>;
