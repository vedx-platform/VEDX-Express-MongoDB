import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import type { sessions } from '../../../../db/schema/session.schema.js';
import { SessionStatus } from './session.constants.js';

export { SessionStatus };

export type SessionRow = InferSelectModel<typeof sessions>;
export type SessionInsert = InferInsertModel<typeof sessions>;
export type SessionUpdate = Partial<Omit<SessionInsert, 'id' | 'createdAt'>>;

export interface CreateSessionInput {
  userId: string;
  tokenHash: string;
  isAdmin?: boolean;
  deviceId: string;
  deviceName?: string | null;
  ipAddress?: string | null;
  userAgent?: string | null;
  permissions?: string;
  membershipId?: string | null;
  roleId?: string | null;
  organizationId?: string | null;
  campusId?: string | null;
  organizationPermissions?: Record<string, string>;
  lastActivityAt?: Date;
  expiresAt: Date;
}

export interface UpdateSessionStatusInput {
  status: SessionStatus;
}
