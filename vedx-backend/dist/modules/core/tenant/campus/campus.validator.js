import { z } from 'zod';
import { CampusStatus } from './campus.constants.js';
export const getByIdSchema = z.object({
    id: z.string().min(1, 'ID is required'),
});
export const campusIdParamSchema = getByIdSchema;
export const listMiniSchema = z.object({
    search: z.string().optional(),
    limit: z.coerce.number().min(1).max(100).optional(),
    status: z.nativeEnum(CampusStatus).optional(),
    ids: z.string().optional(),
    organizationId: z.string().optional(),
});
export const listSchema = z.object({
    cursor: z.string().optional(),
    limit: z.coerce.number().min(1).max(100).optional(),
    status: z.nativeEnum(CampusStatus).optional(),
    isPrimary: z.coerce.boolean().optional(),
    organizationId: z.string().optional(),
    search: z.string().optional(),
    sortBy: z.string().optional(),
    sortOrder: z.enum(['asc', 'desc']).optional(),
});
export const createCampusSchema = z.object({
    name: z
        .string()
        .min(2, 'Name must be at least 2 characters')
        .max(100, 'Name must be at most 100 characters'),
    code: z.string().min(2).max(20).optional(),
    organizationId: z.string().optional(),
    isMainCampus: z.boolean().optional(),
    status: z.nativeEnum(CampusStatus).optional(),
});
export const createSchema = createCampusSchema;
export const updateCampusSchema = createCampusSchema.partial();
export const updateSchema = updateCampusSchema;
export const updateScheduleSchema = z.object({
    workingDays: z.array(z.string()).optional(),
    startTime: z.string().optional(),
    endTime: z.string().optional(),
    hasAssembly: z.boolean().optional(),
    isShiftBased: z.boolean().optional(),
});
export const deleteSchema = z.object({
    reason: z.string().optional(),
});
