import { z } from 'zod';
import { OrganizationType, OrganizationDeliveryMode, OrganizationStatus, } from './organization.constants.js';
export const getByIdSchema = z.object({
    id: z.string().min(1, 'Invalid Organization ID'),
});
export const organizationIdParamSchema = getByIdSchema;
export const listMiniSchema = z.object({
    search: z.string().optional(),
    limit: z.coerce.number().min(1).max(100).optional(),
    status: z.enum(OrganizationStatus).optional(),
    type: z.nativeEnum(OrganizationType).optional(),
    deliveryMode: z.nativeEnum(OrganizationDeliveryMode).optional(),
    ids: z.string().optional(),
});
export const listSchema = z.object({
    cursor: z.string().optional(),
    limit: z.coerce.number().min(1).max(100).optional(),
    status: z.nativeEnum(OrganizationStatus).optional(),
    type: z.nativeEnum(OrganizationType).optional(),
    deliveryMode: z.nativeEnum(OrganizationDeliveryMode).optional(),
    verified: z.coerce.boolean().optional(),
    search: z.string().optional(),
    sortBy: z.string().optional(),
    sortOrder: z.enum(['asc', 'desc']).optional(),
});
export const createOrganizationSchema = z.object({
    name: z
        .string()
        .min(2, 'Name must be at least 2 characters')
        .max(100, 'Name must be at most 100 characters'),
    code: z.string().min(2).max(20).optional(),
    type: z.nativeEnum(OrganizationType, {
        message: 'Invalid organization type',
    }),
    deliveryMode: z
        .nativeEnum(OrganizationDeliveryMode)
        .optional()
        .default(OrganizationDeliveryMode.ONSITE),
    tagline: z.string().max(100).optional().nullable(),
    description: z.string().max(2000).optional().nullable(),
    logoId: z.string().uuid().optional().nullable(),
    establishedAt: z.string().or(z.date()).optional().nullable(),
});
export const createSchema = createOrganizationSchema;
export const updateOrganizationSchema = z.object({
    name: z.string().min(2).max(100).optional(),
    code: z.string().min(2).max(20).optional(),
    tagline: z.string().max(100).optional().nullable(),
    description: z.string().max(2000).optional().nullable(),
    type: z.nativeEnum(OrganizationType).optional(),
    deliveryMode: z.nativeEnum(OrganizationDeliveryMode).optional(),
    status: z.nativeEnum(OrganizationStatus).optional(),
    logoId: z.string().uuid().optional().nullable(),
    establishedAt: z.string().or(z.date()).optional().nullable(),
});
export const updateSchema = updateOrganizationSchema;
export const verifySchema = z.object({
    verified: z.boolean(),
});
