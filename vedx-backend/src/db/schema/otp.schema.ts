import {
  pgTable,
  uuid,
  varchar,
  smallint,
  timestamp,
  text,
  index,
  check,
} from 'drizzle-orm/pg-core';
import { sql } from 'drizzle-orm';
import { otpPurposeEnum, otpStatusEnum } from './enums.schema.js';
import { OtpStatus } from '../../modules/core/identity/otp/otp.enums.js';

// ╔══════════════════════════════════════════════╗
// ║            OTP LOGS TABLE                    ║
// ╚══════════════════════════════════════════════╝
export const otpLogs = pgTable(
  'otp_logs',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    phone: varchar('phone', { length: 20 }).notNull(),
    purpose: otpPurposeEnum('purpose').notNull(),
    status: otpStatusEnum('status').notNull().default(OtpStatus.PENDING),
    attempts: smallint('attempts').notNull().default(0),
    ipAddress: varchar('ip_address', { length: 45 }),
    userAgent: text('user_agent'),
    verifiedAt: timestamp('verified_at', { withTimezone: true }),
    expiresAt: timestamp('expires_at', { withTimezone: true }).notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    index('idx_otp_logs_phone_purpose_created').on(table.phone, table.purpose, table.createdAt),
    check('chk_otp_logs_attempts_non_negative', sql`"attempts" >= 0`),
  ],
);
