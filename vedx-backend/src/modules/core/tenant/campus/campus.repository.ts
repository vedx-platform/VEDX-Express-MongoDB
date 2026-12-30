import { eq, and, isNull, inArray, desc, or, ilike, lt } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { campuses } from '../../../../db/schema/organization.schema.js';
import type { CampusRow, CampusInsert, CampusUpdate } from './campus.types.js';
import { CampusStatus } from './campus.enums.js';

export const CampusRepository = {
  findPaginated: async (options: {
    organizationId?: string;
    status?: CampusStatus;
    search?: string;
    limit?: number;
    cursor?: string;
  }): Promise<{ data: CampusRow[]; nextCursor: string | null }> => {
    const db = getDb();
    const limit = options.limit || 20;
    const conditions = [isNull(campuses.deletedAt)];

    if (options.organizationId)
      conditions.push(eq(campuses.organizationId, options.organizationId));
    if (options.status) conditions.push(eq(campuses.status, options.status));
    if (options.search) {
      conditions.push(
        or(
          ilike(campuses.name, `%${options.search}%`),
          ilike(campuses.code, `%${options.search}%`),
        )!,
      );
    }
    if (options.cursor) {
      try {
        const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
        if (decoded?.createdAt && decoded?.id) {
          conditions.push(
            or(
              lt(campuses.createdAt, new Date(decoded.createdAt)),
              and(eq(campuses.createdAt, new Date(decoded.createdAt)), lt(campuses.id, decoded.id)),
            )!,
          );
        }
      } catch {
        // ignore invalid cursor
      }
    }

    const rows = await db
      .select()
      .from(campuses)
      .where(and(...conditions))
      .orderBy(desc(campuses.createdAt), desc(campuses.id))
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
  findById: async (id: string): Promise<CampusRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(campuses)
      .where(and(eq(campuses.id, id), isNull(campuses.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByIds: async (ids: string[]): Promise<CampusRow[]> => {
    if (!ids.length) return [];
    const db = getDb();
    return db
      .select()
      .from(campuses)
      .where(and(inArray(campuses.id, ids), isNull(campuses.deletedAt)));
  },

  findByOrgAndCode: async (organizationId: string, code: string): Promise<CampusRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(campuses)
      .where(
        and(
          eq(campuses.organizationId, organizationId),
          eq(campuses.code, code),
          isNull(campuses.deletedAt),
        ),
      )
      .limit(1);
    return row ?? null;
  },

  findByOrganizationId: async (organizationId: string): Promise<CampusRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(campuses)
      .where(and(eq(campuses.organizationId, organizationId), isNull(campuses.deletedAt)));
  },

  create: async (data: CampusInsert): Promise<CampusRow> => {
    const db = getDb();
    const [row] = await db.insert(campuses).values(data).returning();
    return row;
  },

  update: async (id: string, data: CampusUpdate): Promise<CampusRow | null> => {
    const db = getDb();
    const [row] = await db
      .update(campuses)
      .set({ ...data, updatedAt: new Date() })
      .where(and(eq(campuses.id, id), isNull(campuses.deletedAt)))
      .returning();
    return row ?? null;
  },

  softDelete: async (id: string, deletedBy?: string): Promise<boolean> => {
    const db = getDb();
    const [row] = await db
      .update(campuses)
      .set({
        deletedAt: new Date(),
        status: CampusStatus.ARCHIVED,
        updatedBy: deletedBy || null,
        updatedAt: new Date(),
      })
      .where(and(eq(campuses.id, id), isNull(campuses.deletedAt)))
      .returning();
    return !!row;
  },
};
