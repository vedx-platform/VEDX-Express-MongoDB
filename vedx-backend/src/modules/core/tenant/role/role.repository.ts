import { eq, and, isNull, inArray, desc, lt, or, ilike } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { roles } from '../../../../db/schema/role.schema.js';
import type { RoleRow, RoleInsert, RoleUpdate } from './role.types.js';

export const RoleRepository = {
  findPaginated: async (options: {
    limit?: number;
    organizationId?: string;
    campusId?: string;
    category?: string;
    search?: string;
    cursor?: string;
  }): Promise<{ data: RoleRow[]; nextCursor: string | null }> => {
    const db = getDb();
    const limit = options.limit || 20;
    const conditions = [isNull(roles.deletedAt)];

    if (options.organizationId) conditions.push(eq(roles.organizationId, options.organizationId));
    if (options.campusId) conditions.push(eq(roles.campusId, options.campusId));
    if (options.search) {
      conditions.push(
        or(ilike(roles.name, `%${options.search}%`), ilike(roles.code, `%${options.search}%`))!,
      );
    }
    if (options.cursor) {
      try {
        const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
        if (decoded?.createdAt && decoded?.id) {
          conditions.push(
            or(
              lt(roles.createdAt, new Date(decoded.createdAt)),
              and(eq(roles.createdAt, new Date(decoded.createdAt)), lt(roles.id, decoded.id)),
            )!,
          );
        }
      } catch {
        // ignore invalid cursor
      }
    }

    const rows = await db
      .select()
      .from(roles)
      .where(and(...conditions))
      .orderBy(desc(roles.createdAt), desc(roles.id))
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

  findById: async (id: string): Promise<RoleRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(roles)
      .where(and(eq(roles.id, id), isNull(roles.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByIds: async (ids: string[]): Promise<RoleRow[]> => {
    if (!ids.length) return [];
    const db = getDb();
    return db
      .select()
      .from(roles)
      .where(and(inArray(roles.id, ids), isNull(roles.deletedAt)));
  },

  findByOrganizationId: async (organizationId: string): Promise<RoleRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(roles)
      .where(and(eq(roles.organizationId, organizationId), isNull(roles.deletedAt)));
  },

  findByCampusId: async (campusId: string): Promise<RoleRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(roles)
      .where(and(eq(roles.campusId, campusId), isNull(roles.deletedAt)));
  },

  findByCode: async (organizationId: string, code: string): Promise<RoleRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(roles)
      .where(
        and(
          eq(roles.organizationId, organizationId),
          eq(roles.code, code),
          isNull(roles.deletedAt),
        ),
      )
      .limit(1);
    return row ?? null;
  },

  create: async (data: RoleInsert): Promise<RoleRow> => {
    const db = getDb();
    const [row] = await db.insert(roles).values(data).returning();
    return row;
  },

  update: async (id: string, data: RoleUpdate): Promise<RoleRow | null> => {
    const db = getDb();
    const [row] = await db
      .update(roles)
      .set({ ...data, updatedAt: new Date() })
      .where(and(eq(roles.id, id), isNull(roles.deletedAt)))
      .returning();
    return row ?? null;
  },

  softDelete: async (id: string, deletedBy?: string): Promise<boolean> => {
    const db = getDb();
    const [row] = await db
      .update(roles)
      .set({
        deletedAt: new Date(),
        updatedBy: deletedBy || null,
        updatedAt: new Date(),
      })
      .where(and(eq(roles.id, id), isNull(roles.deletedAt)))
      .returning();
    return !!row;
  },
};
