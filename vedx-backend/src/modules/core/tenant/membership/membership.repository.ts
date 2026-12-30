import { eq, and, isNull, inArray, desc, lt, or, ilike } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { memberships } from '../../../../db/schema/organization.schema.js';
import type { MembershipRow, MembershipInsert, MembershipUpdate } from './membership.types.js';
import { MembershipStatus } from './membership.enums.js';

export const MembershipRepository = {
  findPaginated: async (options: {
    limit?: number;
    status?: MembershipStatus;
    organizationId?: string;
    campusId?: string;
    roleId?: string;
    userId?: string;
    search?: string;
    cursor?: string;
  }): Promise<{ data: MembershipRow[]; nextCursor: string | null }> => {
    const db = getDb();
    const limit = options.limit || 20;
    const conditions = [isNull(memberships.deletedAt)];

    if (options.organizationId)
      conditions.push(eq(memberships.organizationId, options.organizationId));
    if (options.campusId) conditions.push(eq(memberships.campusId, options.campusId));
    if (options.roleId) conditions.push(eq(memberships.roleId, options.roleId));
    if (options.userId) conditions.push(eq(memberships.userId, options.userId));
    if (options.status) conditions.push(eq(memberships.status, options.status));
    if (options.cursor) {
      try {
        const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
        if (decoded?.createdAt && decoded?.id) {
          conditions.push(
            or(
              lt(memberships.createdAt, new Date(decoded.createdAt)),
              and(
                eq(memberships.createdAt, new Date(decoded.createdAt)),
                lt(memberships.id, decoded.id),
              ),
            )!,
          );
        }
      } catch {
        // ignore invalid cursor
      }
    }

    const rows = await db
      .select()
      .from(memberships)
      .where(and(...conditions))
      .orderBy(desc(memberships.createdAt), desc(memberships.id))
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

  findById: async (id: string): Promise<MembershipRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(memberships)
      .where(and(eq(memberships.id, id), isNull(memberships.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByIds: async (ids: string[]): Promise<MembershipRow[]> => {
    if (!ids.length) return [];
    const db = getDb();
    return db
      .select()
      .from(memberships)
      .where(and(inArray(memberships.id, ids), isNull(memberships.deletedAt)));
  },

  findByUserAndOrganization: async (
    userId: string,
    organizationId: string,
  ): Promise<MembershipRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(memberships)
      .where(
        and(
          eq(memberships.userId, userId),
          eq(memberships.organizationId, organizationId),
          isNull(memberships.deletedAt),
        ),
      );
  },

  findByUserId: async (userId: string): Promise<MembershipRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(memberships)
      .where(and(eq(memberships.userId, userId), isNull(memberships.deletedAt)));
  },

  findByOrganizationId: async (organizationId: string): Promise<MembershipRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(memberships)
      .where(and(eq(memberships.organizationId, organizationId), isNull(memberships.deletedAt)));
  },

  findByCampusId: async (campusId: string): Promise<MembershipRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(memberships)
      .where(and(eq(memberships.campusId, campusId), isNull(memberships.deletedAt)));
  },

  create: async (data: MembershipInsert): Promise<MembershipRow> => {
    const db = getDb();
    const [row] = await db.insert(memberships).values(data).returning();
    return row;
  },

  update: async (id: string, data: MembershipUpdate): Promise<MembershipRow | null> => {
    const db = getDb();
    const [row] = await db
      .update(memberships)
      .set({ ...data, updatedAt: new Date() })
      .where(and(eq(memberships.id, id), isNull(memberships.deletedAt)))
      .returning();
    return row ?? null;
  },

  softDelete: async (id: string, deletedBy?: string): Promise<boolean> => {
    const db = getDb();
    const [row] = await db
      .update(memberships)
      .set({
        deletedAt: new Date(),
        status: MembershipStatus.REVOKED,
        updatedBy: deletedBy || null,
        updatedAt: new Date(),
      })
      .where(and(eq(memberships.id, id), isNull(memberships.deletedAt)))
      .returning();
    return !!row;
  },
};
