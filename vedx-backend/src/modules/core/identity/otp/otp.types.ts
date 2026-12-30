import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import type { otpLogs } from '../../../../db/schema/otp.schema.js';
import { OtpPurpose, OtpStatus } from './otp.constants.js';

export { OtpPurpose, OtpStatus };

export type OtpLogRow = InferSelectModel<typeof otpLogs>;
export type OtpLogInsert = InferInsertModel<typeof otpLogs>;
export type OtpLogUpdate = Partial<Omit<OtpLogInsert, 'id' | 'createdAt'>>;

export interface OtpState {
  phone: string;
  purpose: OtpPurpose;
  otpHash: string;
  attempts: number;
  createdAt: string;
  expiresAt: string;
}

export interface ChallengeTokenPayload {
  phone: string;
  purpose: OtpPurpose;
  issuedAt: string;
  expiresAt: string;
  metadata?: Record<string, any>;
}

export interface CanResendCheck {
  canResend: boolean;
  retryAfter: number;
}
