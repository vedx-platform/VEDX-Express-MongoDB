import { z } from 'zod';
import { baseQuerySchema } from '../../../../shared/schemas/base-query.schema.js';
import { CampusStatus } from './campus.constants.js';

export const getByIdSchema = z.object({
  id: z.string().min(1, 'ID is required'),
});

export const campusIdParamSchema = getByIdSchema;

export const listMiniSchema = z.object({
  search: z.string().optional(),
  limit: z.coerce.number().min(1).max(100).optional(),
  status: z.enum(CampusStatus).optional(),
  ids: z.string().optional(),
  organizationId: z.string().optional(),
});

export const CAMPUS_SORT_FIELDS = ['createdAt', 'updatedAt', 'name', 'code'] as const;

export const listSchema = baseQuerySchema.extend({
  status: z.enum(CampusStatus).optional(),
  isPrimary: z.coerce.boolean().optional(),
  organizationId: z.string().optional(),
});

export const createCampusSchema = z.object({
  name: z
    .string()
    .min(2, 'Name must be at least 2 characters')
    .max(100, 'Name must be at most 100 characters'),
  code: z.string().min(2).max(20).optional(),
  organizationId: z.string().optional(),
  isMainCampus: z.boolean().optional(),
  status: z.enum(CampusStatus).optional(),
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

// ── Inferred Types ────────────────────────────────────────────────────────────
export type GetCampusParams = z.infer<typeof getByIdSchema>;
export type ListCampusQuery = z.infer<typeof listSchema>;
export type ListMiniCampusQuery = z.infer<typeof listMiniSchema>;
export type CreateCampusInputBody = z.infer<typeof createCampusSchema>;
export type UpdateCampusInputBody = z.infer<typeof updateCampusSchema>;
