import { eq, ne, and, desc, asc, lt, or } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { sessions } from '../../../../db/schema/session.schema.js';
import type { SessionRow, SessionInsert, SessionUpdate } from './session.types.js';
import { SessionStatus } from './session.constants.js';

export const SessionRepository = {
  findPaginated: async (options: {
    limit?: number;
    cursor?: string;
    userId?: string;
    organizationId?: string;
    campusId?: string;
    status?: SessionStatus;
  }): Promise<{ data: SessionRow[]; nextCursor: string | null }> => {
    const db = getDb();
    const limit = options.limit || 20;
    const conditions = [];

    if (options.userId) conditions.push(eq(sessions.userId, options.userId));
    if (options.organizationId)
      conditions.push(eq(sessions.organizationId, options.organizationId));
    if (options.campusId) conditions.push(eq(sessions.campusId, options.campusId));
    if (options.status) conditions.push(eq(sessions.status, options.status));
    if (options.cursor) {
      try {
        const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
        if (decoded?.createdAt && decoded?.id) {
          conditions.push(
            or(
              lt(sessions.createdAt, new Date(decoded.createdAt)),
              and(eq(sessions.createdAt, new Date(decoded.createdAt)), lt(sessions.id, decoded.id)),
            )!,
          );
        }
      } catch {
        // ignore invalid cursor
      }
    }

    const rows = await db
      .select()
      .from(sessions)
      .where(conditions.length ? and(...conditions) : undefined)
      .orderBy(desc(sessions.createdAt), desc(sessions.id))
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

  findById: async (id: string): Promise<SessionRow | null> => {
    const db = getDb();
    const [row] = await db.select().from(sessions).where(eq(sessions.id, id)).limit(1);
    return row ?? null;
  },

  findByTokenHash: async (tokenHash: string): Promise<SessionRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(sessions)
      .where(eq(sessions.tokenHash, tokenHash))
      .limit(1);
    return row ?? null;
  },

  findByUserId: async (userId: string): Promise<SessionRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(sessions)
      .where(eq(sessions.userId, userId))
      .orderBy(desc(sessions.createdAt));
  },

  findActiveByUserId: async (userId: string): Promise<SessionRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(sessions)
      .where(and(eq(sessions.userId, userId), eq(sessions.status, SessionStatus.ACTIVE)))
      .orderBy(desc(sessions.createdAt));
  },

  findByMembershipId: async (membershipId: string): Promise<SessionRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(sessions)
      .where(eq(sessions.membershipId, membershipId))
      .orderBy(desc(sessions.createdAt));
  },

  findByOrganizationId: async (organizationId: string): Promise<SessionRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(sessions)
      .where(eq(sessions.organizationId, organizationId))
      .orderBy(desc(sessions.createdAt));
  },

  findByCampusId: async (campusId: string): Promise<SessionRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(sessions)
      .where(eq(sessions.campusId, campusId))
      .orderBy(desc(sessions.createdAt));
  },

  findByDeviceAndMembership: async (
    userId: string,
    membershipId: string,
    deviceId: string,
  ): Promise<SessionRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(sessions)
      .where(
        and(
          eq(sessions.userId, userId),
          eq(sessions.membershipId, membershipId),
          eq(sessions.deviceId, deviceId),
        ),
      )
      .limit(1);
    return row ?? null;
  },

  countActive: async ({
    userId,
    membershipId,
  }: {
    userId?: string;
    membershipId?: string | null;
  }): Promise<number> => {
    const db = getDb();
    const conditions = [eq(sessions.status, SessionStatus.ACTIVE)];
    if (membershipId) {
      conditions.push(eq(sessions.membershipId, membershipId));
    } else if (userId) {
      conditions.push(eq(sessions.userId, userId));
    }
    const rows = await db
      .select({ id: sessions.id })
      .from(sessions)
      .where(and(...conditions));
    return rows.length;
  },

  findOldestActive: async ({
    userId,
    membershipId,
  }: {
    userId?: string;
    membershipId?: string | null;
  }): Promise<SessionRow | null> => {
    const db = getDb();
    const conditions = [eq(sessions.status, SessionStatus.ACTIVE)];
    if (membershipId) {
      conditions.push(eq(sessions.membershipId, membershipId));
    } else if (userId) {
      conditions.push(eq(sessions.userId, userId));
    }
    const [row] = await db
      .select()
      .from(sessions)
      .where(and(...conditions))
      .orderBy(asc(sessions.createdAt))
      .limit(1);
    return row ?? null;
  },

  create: async (data: SessionInsert): Promise<SessionRow> => {
    const db = getDb();
    const [row] = await db.insert(sessions).values(data).returning();
    return row;
  },

  updateActivity: async (
    id: string,
    lastActivityAt: Date,
    expiresAt: Date,
  ): Promise<SessionRow | null> => {
    const db = getDb();
    const [row] = await db
      .update(sessions)
      .set({ lastActivityAt, expiresAt })
      .where(eq(sessions.id, id))
      .returning();
    return row ?? null;
  },

  updateContext: async (
    id: string,
    updates: {
      membershipId: string | null;
      organizationId: string | null;
      campusId: string | null;
      roleId: string | null;
      permissions: string;
      lastActivityAt?: Date;
      expiresAt?: Date;
    },
  ): Promise<SessionRow | null> => {
    const db = getDb();
    const [row] = await db.update(sessions).set(updates).where(eq(sessions.id, id)).returning();
    return row ?? null;
  },

  updateStatus: async (id: string, status: SessionStatus): Promise<SessionRow | null> => {
    const db = getDb();
    const [row] = await db.update(sessions).set({ status }).where(eq(sessions.id, id)).returning();
    return row ?? null;
  },

  updatePermissions: async (
    id: string,
    permissions: string,
    organizationPermissions?: Record<string, string>,
  ): Promise<SessionRow | null> => {
    const db = getDb();
    const updateData: Partial<SessionUpdate> = { permissions };
    if (organizationPermissions !== undefined) {
      updateData.organizationPermissions = organizationPermissions;
    }
    const [row] = await db.update(sessions).set(updateData).where(eq(sessions.id, id)).returning();
    return row ?? null;
  },

  updateStatusByMembershipId: async (
    membershipId: string,
    status: SessionStatus,
  ): Promise<SessionRow[]> => {
    const db = getDb();
    return db
      .update(sessions)
      .set({ status })
      .where(eq(sessions.membershipId, membershipId))
      .returning();
  },

  updateStatusByOrganizationId: async (
    organizationId: string,
    status: SessionStatus,
  ): Promise<SessionRow[]> => {
    const db = getDb();
    return db
      .update(sessions)
      .set({ status })
      .where(eq(sessions.organizationId, organizationId))
      .returning();
  },

  updateStatusByCampusId: async (
    campusId: string,
    status: SessionStatus,
  ): Promise<SessionRow[]> => {
    const db = getDb();
    return db.update(sessions).set({ status }).where(eq(sessions.campusId, campusId)).returning();
  },

  updateStatusByUserId: async (
    userId: string,
    status: SessionStatus,
    membershipId?: string | null,
  ): Promise<SessionRow[]> => {
    const db = getDb();
    const conditions = [eq(sessions.userId, userId)];
    if (membershipId) {
      conditions.push(eq(sessions.membershipId, membershipId));
    }
    return db
      .update(sessions)
      .set({ status })
      .where(and(...conditions))
      .returning();
  },

  revokeSession: async (id: string): Promise<SessionRow | null> => {
    const db = getDb();
    const [row] = await db
      .update(sessions)
      .set({ status: SessionStatus.REVOKED })
      .where(eq(sessions.id, id))
      .returning();
    return row ?? null;
  },

  revokeAllForUser: async (userId: string, exceptSessionId?: string): Promise<SessionRow[]> => {
    const db = getDb();
    const conditions = [eq(sessions.userId, userId)];
    if (exceptSessionId) {
      conditions.push(ne(sessions.id, exceptSessionId));
    }
    return db
      .update(sessions)
      .set({ status: SessionStatus.REVOKED })
      .where(and(...conditions))
      .returning();
  },

  delete: async (id: string): Promise<boolean> => {
    const db = getDb();
    const [row] = await db.delete(sessions).where(eq(sessions.id, id)).returning();
    return !!row;
  },
};
