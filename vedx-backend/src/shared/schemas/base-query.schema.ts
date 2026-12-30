import { z } from 'zod';

export const baseQuerySchema = z.object({
  search: z.string().trim().optional(),
  cursor: z.string().trim().min(1).optional(),
  limit: z.coerce.number().int().min(1).max(100).default(20),
  sortBy: z.string().trim().optional(),
  sortOrder: z.enum(['asc', 'desc']).default('desc'),
});

export type BaseQuery = z.infer<typeof baseQuerySchema>;
