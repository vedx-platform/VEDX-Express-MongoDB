import { z } from 'zod';
import { baseQuerySchema } from '../../../../shared/schemas/base-query.schema.js';
import { SessionStatus } from './session.constants.js';

export const SESSION_SORT_FIELDS = ['createdAt', 'lastActivityAt', 'expiresAt'] as const;

export const listSessionSchema = baseQuerySchema.extend({
  userId: z.string().uuid().optional(),
  organizationId: z.string().uuid().optional(),
  campusId: z.string().uuid().optional(),
  status: z.enum(SessionStatus).optional(),
});

export const sessionIdParamSchema = z
  .object({
    id: z.string().uuid('Invalid session ID format').optional(),
    sessionId: z.string().uuid('Invalid session ID format').optional(),
  })
  .refine((data) => !!(data.id || data.sessionId), {
    message: 'Session ID is required and must be a valid UUID',
  });

export const createSessionSchema = z.object({
  deviceId: z.string().min(1, 'Device ID is required').max(100),
  deviceName: z.string().max(100).optional(),
});

export const updateSessionStatusSchema = z.object({
  status: z.enum(SessionStatus),
});

export type CreateSessionInputBody = z.infer<typeof createSessionSchema>;
export type UpdateSessionStatusInputBody = z.infer<typeof updateSessionStatusSchema>;
export type ListSessionQuery = z.infer<typeof listSessionSchema>;
