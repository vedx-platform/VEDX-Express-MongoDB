import { z } from 'zod';
import { baseQuerySchema } from '../../../../shared/schemas/base-query.schema.js';

export const PERIOD_SORT_FIELDS = ['createdAt', 'startDate', 'endDate', 'name'] as const;

export const listPeriodSchema = baseQuerySchema.extend({
  organizationId: z.string().uuid().optional(),
  campusId: z.string().uuid().optional(),
  isCurrent: z.string().or(z.boolean()).optional(),
});

export const createPeriodSchema = z.object({
  organizationId: z.string().uuid('Invalid organization ID format'),
  campusId: z.string().uuid('Invalid campus ID format').optional(),
  name: z.string().min(2, 'Name must be at least 2 characters'),
  code: z
    .string()
    .min(2)
    .max(20)
    .regex(/^[A-Z0-9_]+$/, 'Code must contain uppercase letters, numbers, and underscores'),
  startDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'startDate must be YYYY-MM-DD'),
  endDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'endDate must be YYYY-MM-DD'),
  isCurrent: z.boolean().optional(),
});

export const updatePeriodSchema = z.object({
  name: z.string().min(2).optional(),
  startDate: z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .optional(),
  endDate: z
    .string()
    .regex(/^\d{4}-\d{2}-\d{2}$/)
    .optional(),
  isCurrent: z.boolean().optional(),
});

export const periodIdParamSchema = z.object({
  id: z.string().uuid('Invalid academic period ID format'),
});

export type CreateAcademicPeriodInputBody = z.infer<typeof createPeriodSchema>;
export type UpdateAcademicPeriodInputBody = z.infer<typeof updatePeriodSchema>;
export type PeriodIdParam = z.infer<typeof periodIdParamSchema>;
export type ListAcademicPeriodQuery = z.infer<typeof listPeriodSchema>;
