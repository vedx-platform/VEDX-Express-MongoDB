import {
  pgTable,
  uuid,
  varchar,
  timestamp,
  jsonb,
  index,
  uniqueIndex,
  check,
  bigint,
  integer,
  type AnyPgColumn,
} from 'drizzle-orm/pg-core';
import { sql } from 'drizzle-orm';
import { users } from './user.schema.js';
import { organizations } from './organization.schema.js';

// ╔══════════════════════════════════════════════╗
// ║              FILES TABLE                     ║
// ╚══════════════════════════════════════════════╝
export const files = pgTable(
  'files',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    originalName: varchar('original_name', { length: 255 }).notNull(),
    purpose: varchar('purpose', { length: 50 }).notNull(),
    ownerScope: varchar('owner_scope', { length: 20 }).notNull(), // 'USER' | 'ORGANIZATION'
    ownerUserId: uuid('owner_user_id').references((): AnyPgColumn => users.id, {
      onDelete: 'restrict',
    }),
    ownerOrganizationId: uuid('owner_organization_id').references(
      (): AnyPgColumn => organizations.id,
      {
        onDelete: 'restrict',
      },
    ),
    createdBy: uuid('created_by').references((): AnyPgColumn => users.id, { onDelete: 'set null' }),
    status: varchar('status', { length: 30 }).notNull().default('PENDING_UPLOAD'),
    visibility: varchar('visibility', { length: 20 }).notNull().default('PRIVATE'),
    extension: varchar('extension', { length: 20 }).notNull(),
    mimeType: varchar('mime_type', { length: 100 }).notNull(),
    totalAccountedSizeBytes: bigint('total_accounted_size_bytes', { mode: 'number' })
      .notNull()
      .default(0),
    checksumSha256: varchar('checksum_sha256', { length: 64 }),
    expiresAt: timestamp('expires_at', { withTimezone: true }),
    metadata: jsonb('metadata').default({}),
    deletedAt: timestamp('deleted_at', { withTimezone: true }),
    deletedBy: uuid('deleted_by').references((): AnyPgColumn => users.id, { onDelete: 'set null' }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    index('idx_files_extension').on(table.extension),
    index('idx_files_owner_user')
      .on(table.ownerUserId)
      .where(sql`deleted_at IS NULL`),
    index('idx_files_owner_org_purpose')
      .on(table.ownerOrganizationId, table.purpose)
      .where(sql`deleted_at IS NULL`),
    index('idx_files_status_created')
      .on(table.status, table.createdAt)
      .where(sql`deleted_at IS NULL`),
    index('idx_files_purpose').on(table.purpose),
    index('idx_files_created_by')
      .on(table.createdBy)
      .where(sql`deleted_at IS NULL`),
    index('idx_files_retention_expiry')
      .on(table.expiresAt)
      .where(sql`deleted_at IS NULL AND expires_at IS NOT NULL`),
    check(
      'chk_file_owner_scope_exclusivity',
      sql`("owner_scope" = 'USER' AND "owner_user_id" IS NOT NULL AND "owner_organization_id" IS NULL) OR ("owner_scope" = 'ORGANIZATION' AND "owner_organization_id" IS NOT NULL AND "owner_user_id" IS NULL)`,
    ),
    check('chk_files_size_non_negative', sql`"total_accounted_size_bytes" >= 0`),
  ],
);

export const fileAssets = pgTable(
  'file_assets',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    fileId: uuid('file_id')
      .references(() => files.id, { onDelete: 'cascade' })
      .notNull(),
    assetType: varchar('asset_type', { length: 20 }).notNull(), // 'ORIGINAL' | 'THUMBNAIL' | 'VARIANT'
    variantName: varchar('variant_name', { length: 50 }).notNull().default('original'),
    storageKey: varchar('storage_key', { length: 500 }).notNull().unique(),
    bucket: varchar('bucket', { length: 100 }).notNull(),
    provider: varchar('provider', { length: 20 }).notNull().default('S3'),
    mimeType: varchar('mime_type', { length: 100 }).notNull(),
    sizeBytes: bigint('size_bytes', { mode: 'number' }).notNull(),
    checksumSha256: varchar('checksum_sha256', { length: 64 }),
    width: integer('width'),
    height: integer('height'),
    status: varchar('status', { length: 20 }).notNull().default('READY'),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('idx_file_assets_file_variant').on(table.fileId, table.variantName),
    check('chk_file_assets_size_positive', sql`"size_bytes" >= 0`),
    check(
      'chk_file_assets_dimensions',
      sql`("width" IS NULL OR "width" > 0) AND ("height" IS NULL OR "height" > 0)`,
    ),
  ],
);

export const fileLinks = pgTable(
  'file_links',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    fileId: uuid('file_id')
      .references(() => files.id, { onDelete: 'restrict' })
      .notNull(),
    resourceType: varchar('resource_type', { length: 50 }).notNull(),
    resourceId: uuid('resource_id').notNull(),
    purpose: varchar('purpose', { length: 50 }).notNull().default('ATTACHMENT'),
    sortOrder: integer('sort_order').notNull().default(0),
    createdBy: uuid('created_by').references(() => users.id, { onDelete: 'set null' }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    index('idx_file_links_resource').on(table.resourceType, table.resourceId),
    index('idx_file_links_created_by').on(table.createdBy),
    uniqueIndex('idx_file_links_unique_assoc').on(
      table.fileId,
      table.resourceType,
      table.resourceId,
      table.purpose,
    ),
  ],
);

export const fileShares = pgTable(
  'file_shares',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    fileId: uuid('file_id')
      .references(() => files.id, { onDelete: 'cascade' })
      .notNull(),
    sharedByUserId: uuid('shared_by_user_id')
      .references(() => users.id, { onDelete: 'cascade' })
      .notNull(),
    sharedWithUserId: uuid('shared_with_user_id')
      .references(() => users.id, { onDelete: 'cascade' })
      .notNull(),
    permissionLevel: varchar('permission_level', { length: 20 }).notNull().default('VIEW'), // 'VIEW' | 'DOWNLOAD'
    expiresAt: timestamp('expires_at', { withTimezone: true }),
    revokedAt: timestamp('revoked_at', { withTimezone: true }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    index('idx_file_shares_recipient')
      .on(table.sharedWithUserId)
      .where(sql`revoked_at IS NULL`),
    index('idx_file_shares_file').on(table.fileId),
    uniqueIndex('idx_file_shares_unique_active')
      .on(table.fileId, table.sharedWithUserId)
      .where(sql`revoked_at IS NULL`),
    check('chk_file_shares_no_self_share', sql`"shared_by_user_id" != "shared_with_user_id"`),
  ],
);

export const fileUploadSessions = pgTable(
  'file_upload_sessions',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    fileId: uuid('file_id')
      .references(() => files.id, { onDelete: 'cascade' })
      .notNull(),
    uploadType: varchar('upload_type', { length: 20 }).notNull(), // 'SINGLE' | 'MULTIPART'
    s3UploadId: varchar('s3_upload_id', { length: 255 }),
    storageKey: varchar('storage_key', { length: 500 }).notNull(),
    reservedBytes: bigint('reserved_bytes', { mode: 'number' }).notNull(),
    ownerScope: varchar('owner_scope', { length: 20 }).notNull(),
    ownerUserId: uuid('owner_user_id').references((): AnyPgColumn => users.id, {
      onDelete: 'cascade',
    }),
    ownerOrganizationId: uuid('owner_organization_id').references(
      (): AnyPgColumn => organizations.id,
      {
        onDelete: 'cascade',
      },
    ),
    status: varchar('status', { length: 20 }).notNull().default('ACTIVE'),
    expiresAt: timestamp('expires_at', { withTimezone: true }).notNull(),
    completedAt: timestamp('completed_at', { withTimezone: true }),
    createdBy: uuid('created_by').references((): AnyPgColumn => users.id, {
      onDelete: 'set null',
    }),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    index('idx_upload_sessions_status_expiry').on(table.status, table.expiresAt),
    index('idx_upload_sessions_file_id').on(table.fileId),
    index('idx_upload_sessions_creator_active').on(table.createdBy, table.status),
    check('chk_upload_sessions_reserved_bytes', sql`"reserved_bytes" >= 0`),
    check(
      'chk_upload_session_owner_scope',
      sql`("owner_scope" = 'USER' AND "owner_user_id" IS NOT NULL AND "owner_organization_id" IS NULL) OR ("owner_scope" = 'ORGANIZATION' AND "owner_organization_id" IS NOT NULL AND "owner_user_id" IS NULL)`,
    ),
  ],
);

export const fileStorageQuotas = pgTable(
  'file_storage_quotas',
  {
    id: uuid('id').primaryKey().defaultRandom(),
    ownerScope: varchar('owner_scope', { length: 20 }).notNull(), // 'USER' | 'ORGANIZATION'
    ownerId: uuid('owner_id').notNull(),
    maxBytes: bigint('max_bytes', { mode: 'number' }).notNull(),
    reservedBytes: bigint('reserved_bytes', { mode: 'number' }).notNull().default(0),
    usedBytes: bigint('used_bytes', { mode: 'number' }).notNull().default(0),
    createdAt: timestamp('created_at', { withTimezone: true }).notNull().defaultNow(),
    updatedAt: timestamp('updated_at', { withTimezone: true }).notNull().defaultNow(),
  },
  (table) => [
    uniqueIndex('idx_quotas_owner').on(table.ownerScope, table.ownerId),
    check('chk_quotas_non_negative', sql`"reserved_bytes" >= 0 AND "used_bytes" >= 0`),
    check('chk_quotas_max_bytes_positive', sql`"max_bytes" >= 0`),
  ],
);
