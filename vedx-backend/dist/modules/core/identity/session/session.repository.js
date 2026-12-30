import { eq, ne, and, desc, asc, lt, or } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { sessions } from '../../../../db/schema/session.schema.js';
import { SessionStatus } from './session.constants.js';
export const SessionRepository = {
    findPaginated: async (options) => {
        const db = getDb();
        const limit = options.limit || 20;
        const conditions = [];
        if (options.userId)
            conditions.push(eq(sessions.userId, options.userId));
        if (options.organizationId)
            conditions.push(eq(sessions.organizationId, options.organizationId));
        if (options.campusId)
            conditions.push(eq(sessions.campusId, options.campusId));
        if (options.status)
            conditions.push(eq(sessions.status, options.status));
        if (options.cursor) {
            try {
                const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
                if (decoded?.createdAt && decoded?.id) {
                    conditions.push(or(lt(sessions.createdAt, new Date(decoded.createdAt)), and(eq(sessions.createdAt, new Date(decoded.createdAt)), lt(sessions.id, decoded.id))));
                }
            }
            catch {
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
        let nextCursor = null;
        if (hasMore && data.length > 0) {
            const last = data[data.length - 1];
            nextCursor = Buffer.from(JSON.stringify({ createdAt: last.createdAt.toISOString(), id: last.id })).toString('base64url');
        }
        return { data, nextCursor };
    },
    findById: async (id) => {
        const db = getDb();
        const [row] = await db.select().from(sessions).where(eq(sessions.id, id)).limit(1);
        return row ?? null;
    },
    findByTokenHash: async (tokenHash) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(sessions)
            .where(eq(sessions.tokenHash, tokenHash))
            .limit(1);
        return row ?? null;
    },
    findByUserId: async (userId) => {
        const db = getDb();
        return db
            .select()
            .from(sessions)
            .where(eq(sessions.userId, userId))
            .orderBy(desc(sessions.createdAt));
    },
    findActiveByUserId: async (userId) => {
        const db = getDb();
        return db
            .select()
            .from(sessions)
            .where(and(eq(sessions.userId, userId), eq(sessions.status, SessionStatus.ACTIVE)))
            .orderBy(desc(sessions.createdAt));
    },
    findByMembershipId: async (membershipId) => {
        const db = getDb();
        return db
            .select()
            .from(sessions)
            .where(eq(sessions.membershipId, membershipId))
            .orderBy(desc(sessions.createdAt));
    },
    findByOrganizationId: async (organizationId) => {
        const db = getDb();
        return db
            .select()
            .from(sessions)
            .where(eq(sessions.organizationId, organizationId))
            .orderBy(desc(sessions.createdAt));
    },
    findByCampusId: async (campusId) => {
        const db = getDb();
        return db
            .select()
            .from(sessions)
            .where(eq(sessions.campusId, campusId))
            .orderBy(desc(sessions.createdAt));
    },
    findByDeviceAndMembership: async (userId, membershipId, deviceId) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(sessions)
            .where(and(eq(sessions.userId, userId), eq(sessions.membershipId, membershipId), eq(sessions.deviceId, deviceId)))
            .limit(1);
        return row ?? null;
    },
    countActive: async ({ userId, membershipId, }) => {
        const db = getDb();
        const conditions = [eq(sessions.status, SessionStatus.ACTIVE)];
        if (membershipId) {
            conditions.push(eq(sessions.membershipId, membershipId));
        }
        else if (userId) {
            conditions.push(eq(sessions.userId, userId));
        }
        const rows = await db
            .select({ id: sessions.id })
            .from(sessions)
            .where(and(...conditions));
        return rows.length;
    },
    findOldestActive: async ({ userId, membershipId, }) => {
        const db = getDb();
        const conditions = [eq(sessions.status, SessionStatus.ACTIVE)];
        if (membershipId) {
            conditions.push(eq(sessions.membershipId, membershipId));
        }
        else if (userId) {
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
    create: async (data) => {
        const db = getDb();
        const [row] = await db.insert(sessions).values(data).returning();
        return row;
    },
    updateActivity: async (id, lastActivityAt, expiresAt) => {
        const db = getDb();
        const [row] = await db
            .update(sessions)
            .set({ lastActivityAt, expiresAt })
            .where(eq(sessions.id, id))
            .returning();
        return row ?? null;
    },
    updateContext: async (id, updates) => {
        const db = getDb();
        const [row] = await db.update(sessions).set(updates).where(eq(sessions.id, id)).returning();
        return row ?? null;
    },
    updateStatus: async (id, status) => {
        const db = getDb();
        const [row] = await db.update(sessions).set({ status }).where(eq(sessions.id, id)).returning();
        return row ?? null;
    },
    updatePermissions: async (id, permissions, organizationPermissions) => {
        const db = getDb();
        const updateData = { permissions };
        if (organizationPermissions !== undefined) {
            updateData.organizationPermissions = organizationPermissions;
        }
        const [row] = await db.update(sessions).set(updateData).where(eq(sessions.id, id)).returning();
        return row ?? null;
    },
    updateStatusByMembershipId: async (membershipId, status) => {
        const db = getDb();
        return db
            .update(sessions)
            .set({ status })
            .where(eq(sessions.membershipId, membershipId))
            .returning();
    },
    updateStatusByOrganizationId: async (organizationId, status) => {
        const db = getDb();
        return db
            .update(sessions)
            .set({ status })
            .where(eq(sessions.organizationId, organizationId))
            .returning();
    },
    updateStatusByCampusId: async (campusId, status) => {
        const db = getDb();
        return db.update(sessions).set({ status }).where(eq(sessions.campusId, campusId)).returning();
    },
    updateStatusByUserId: async (userId, status, membershipId) => {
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
    revokeSession: async (id) => {
        const db = getDb();
        const [row] = await db
            .update(sessions)
            .set({ status: SessionStatus.REVOKED })
            .where(eq(sessions.id, id))
            .returning();
        return row ?? null;
    },
    revokeAllForUser: async (userId, exceptSessionId) => {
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
    delete: async (id) => {
        const db = getDb();
        const [row] = await db.delete(sessions).where(eq(sessions.id, id)).returning();
        return !!row;
    },
};
