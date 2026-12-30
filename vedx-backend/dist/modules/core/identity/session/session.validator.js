import { z } from 'zod';
import { SessionStatus } from './session.constants.js';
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
    status: z.nativeEnum(SessionStatus),
});
