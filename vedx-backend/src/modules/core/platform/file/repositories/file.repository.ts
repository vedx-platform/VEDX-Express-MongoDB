import { eq, and, isNull, inArray, lt, desc, or, ilike, sql } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { files, fileLinks } from '../../../../../db/schema/file.schema.js';
import { FileStatus, FileVisibility, OwnerScope } from '../file.constants.js';
import type { FileRow, FileInsert, FileUpdate } from '../file.types.js';

export const FileRepository = {
  findPaginatedByOwner: async (
    ownerScope: OwnerScope,
    ownerId: string,
    options: {
      limit?: number;
      cursor?: string;
      status?: FileStatus;
      visibility?: FileVisibility;
      search?: string;
    } = {},
    executor?: any,
  ): Promise<{ data: FileRow[]; nextCursor: string | null }> => {
    const db = executor || getDb();
    const limit = options.limit || 20;
    const conditions = [isNull(files.deletedAt)];

    if (ownerScope === OwnerScope.USER) {
      conditions.push(eq(files.ownerScope, OwnerScope.USER), eq(files.ownerUserId, ownerId));
    } else {
      conditions.push(
        eq(files.ownerScope, OwnerScope.ORGANIZATION),
        eq(files.ownerOrganizationId, ownerId),
      );
    }

    if (options.status) conditions.push(eq(files.status, options.status));
    if (options.visibility) conditions.push(eq(files.visibility, options.visibility));
    if (options.search) {
      conditions.push(ilike(files.originalName, `%${options.search}%`));
    }
    if (options.cursor) {
      try {
        const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
        if (decoded?.createdAt && decoded?.id) {
          conditions.push(
            or(
              lt(files.createdAt, new Date(decoded.createdAt)),
              and(eq(files.createdAt, new Date(decoded.createdAt)), lt(files.id, decoded.id)),
            )!,
          );
        }
      } catch {
        // ignore invalid cursor
      }
    }

    const rows = await db
      .select()
      .from(files)
      .where(and(...conditions))
      .orderBy(desc(files.createdAt), desc(files.id))
      .limit(limit + 1);

    const hasMore = rows.length > limit;
    const data = hasMore ? rows.slice(0, limit) : rows;

    let nextCursor: string | null = null;
    if (hasMore && data.length > 0) {
      const last = data[data.length - 1];
      nextCursor = Buffer.from(
        JSON.stringify({ createdAt: last.createdAt.toISOString(), id: last.id }),
      ).toString('base64url');
    }

    return { data, nextCursor };
  },

  findById: async (id: string, executor?: any): Promise<FileRow | null> => {
    const db = executor || getDb();
    const [row] = await db
      .select()
      .from(files)
      .where(and(eq(files.id, id), isNull(files.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByIdIncludingDeleted: async (id: string, executor?: any): Promise<FileRow | null> => {
    const db = executor || getDb();
    const [row] = await db.select().from(files).where(eq(files.id, id)).limit(1);
    return row ?? null;
  },

  findByOwner: async (
    ownerScope: OwnerScope,
    ownerId: string,
    executor?: any,
  ): Promise<FileRow[]> => {
    const db = executor || getDb();
    if (ownerScope === OwnerScope.USER) {
      return db
        .select()
        .from(files)
        .where(
          and(
            eq(files.ownerScope, OwnerScope.USER),
            eq(files.ownerUserId, ownerId),
            isNull(files.deletedAt),
          ),
        );
    }

    return db
      .select()
      .from(files)
      .where(
        and(
          eq(files.ownerScope, OwnerScope.ORGANIZATION),
          eq(files.ownerOrganizationId, ownerId),
          isNull(files.deletedAt),
        ),
      );
  },

  create: async (data: FileInsert, executor?: any): Promise<FileRow> => {
    const db = executor || getDb();
    const [row] = await db.insert(files).values(data).returning();
    return row;
  },

  update: async (id: string, data: FileUpdate, executor?: any): Promise<FileRow | null> => {
    const db = executor || getDb();
    const [row] = await db
      .update(files)
      .set({ ...data, updatedAt: new Date() })
      .where(and(eq(files.id, id), isNull(files.deletedAt)))
      .returning();
    return row ?? null;
  },

  softDelete: async (id: string, deletedBy?: string, executor?: any): Promise<boolean> => {
    const db = executor || getDb();
    const [row] = await db
      .update(files)
      .set({
        deletedAt: new Date(),
        deletedBy: deletedBy || null,
        status: FileStatus.PENDING_DELETION,
        updatedAt: new Date(),
      })
      .where(and(eq(files.id, id), isNull(files.deletedAt)))
      .returning();
    return !!row;
  },

  softDeleteMany: async (ids: string[], deletedBy?: string, executor?: any): Promise<number> => {
    if (ids.length === 0) return 0;
    const db = executor || getDb();
    const rows = await db
      .update(files)
      .set({
        deletedAt: new Date(),
        deletedBy: deletedBy || null,
        status: FileStatus.PENDING_DELETION,
        updatedAt: new Date(),
      })
      .where(and(inArray(files.id, ids), isNull(files.deletedAt)))
      .returning();
    return rows.length;
  },

  hardDelete: async (id: string, executor?: any): Promise<boolean> => {
    const db = executor || getDb();
    const [deleted] = await db.delete(files).where(eq(files.id, id)).returning();
    return !!deleted;
  },

  findStalePending: async (threshold: Date, executor?: any): Promise<FileRow[]> => {
    const db = executor || getDb();
    return db
      .select()
      .from(files)
      .where(
        and(
          eq(files.status, FileStatus.PENDING_UPLOAD),
          lt(files.createdAt, threshold),
          isNull(files.deletedAt),
        ),
      );
  },

  findUnlinkedDrafts: async (threshold: Date, executor?: any): Promise<FileRow[]> => {
    const db = executor || getDb();
    // Files with status READY, created before threshold, that have no rows in file_links
    const rows = await db
      .select({ file: files })
      .from(files)
      .leftJoin(fileLinks, eq(files.id, fileLinks.fileId))
      .where(
        and(
          eq(files.status, FileStatus.READY),
          lt(files.createdAt, threshold),
          isNull(files.deletedAt),
          isNull(fileLinks.id),
        ),
      );
    return rows.map((r: { file: FileRow }) => r.file);
  },

  findRetentionExpired: async (threshold: Date, executor?: any): Promise<FileRow[]> => {
    const db = executor || getDb();
    return db
      .select()
      .from(files)
      .where(
        and(
          eq(files.status, FileStatus.READY),
          lt(files.expiresAt, threshold),
          isNull(files.deletedAt),
        ),
      );
  },
};
