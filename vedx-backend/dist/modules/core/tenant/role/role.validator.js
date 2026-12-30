import { z } from 'zod';
import { Role } from './role.constants.js';
export const getByIdSchema = z.object({
    id: z.string().min(1, 'ID is required'),
});
export const roleIdParamSchema = getByIdSchema;
export const listSchema = z.object({
    cursor: z.string().optional(),
    limit: z.string().or(z.number()).optional(),
    category: z.string().optional(),
    organizationId: z.string().optional(),
    campusId: z.string().optional(),
    search: z.string().optional(),
    sortBy: z.string().optional(),
    sortOrder: z.string().optional(),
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
    category: z.nativeEnum(Role).or(z.string()).optional(),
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
