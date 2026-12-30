import {
  pgTable,
  uuid,
  varchar,
  boolean,
  text,
  timestamp,
  jsonb,
  index,
  type AnyPgColumn,
} from 'drizzle-orm/pg-core';
import { sessionStatusEnum } from './enums.schema.js';
import { SessionStatus } from '../../modules/core/identity/session/session.enums.js';
import { users } from './user.schema.js';
import { memberships, organizations, campuses } from './organization.schema.js';
import { roles } from './role.schema.js';

// ╔══════════════════════════════════════════════╗
// ║            SESSIONS TABLE                    ║
// ╚══════════════════════════════════════════════╝
export const sessions = pgTable(
  'sessions',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    userId: uuid('user_id')
      .notNull()
      .references((): AnyPgColumn => users.id, { onDelete: 'cascade' }),
    tokenHash: varchar('token_hash', { length: 64 }).notNull().unique(),
    membershipId: uuid('membership_id').references((): AnyPgColumn => memberships.id, {
      onDelete: 'set null',
    }),
    roleId: uuid('role_id').references((): AnyPgColumn => roles.id, { onDelete: 'set null' }),
    organizationId: uuid('organization_id').references((): AnyPgColumn => organizations.id, {
      onDelete: 'set null',
    }),
    campusId: uuid('campus_id').references((): AnyPgColumn => campuses.id, {
      onDelete: 'set null',
    }),
    deviceId: varchar('device_id', { length: 100 }).notNull(),
    deviceName: varchar('device_name', { length: 100 }),
    ipAddress: varchar('ip_address', { length: 45 }),
    userAgent: text('user_agent'),
    isAdmin: boolean('is_admin').notNull().default(false),
    status: sessionStatusEnum('status').notNull().default(SessionStatus.ACTIVE),
    permissions: text('permissions').notNull().default('0'),
    organizationPermissions: jsonb('organization_permissions')
      .$type<Record<string, string>>()
      .notNull()
      .default({}),
    lastActivityAt: timestamp('last_activity_at', { withTimezone: true }).notNull().defaultNow(),
    expiresAt: timestamp('expires_at', { withTimezone: true }).notNull(),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    index('idx_sessions_user_status').on(table.userId, table.status),
    index('idx_sessions_organization_status').on(table.organizationId, table.status),
    index('idx_sessions_membership_status').on(table.membershipId, table.status),
    index('idx_sessions_user_device').on(table.userId, table.deviceId),
    index('idx_sessions_campus_id').on(table.campusId),
    index('idx_sessions_role_id').on(table.roleId),
    index('idx_sessions_expires_at').on(table.expiresAt),
  ],
);
