import { eq, and, isNull, inArray, desc, lt, or } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { memberships } from '../../../../db/schema/organization.schema.js';
import { MembershipStatus } from './membership.enums.js';
export const MembershipRepository = {
    findPaginated: async (options) => {
        const db = getDb();
        const limit = options.limit || 20;
        const conditions = [isNull(memberships.deletedAt)];
        if (options.organizationId)
            conditions.push(eq(memberships.organizationId, options.organizationId));
        if (options.campusId)
            conditions.push(eq(memberships.campusId, options.campusId));
        if (options.roleId)
            conditions.push(eq(memberships.roleId, options.roleId));
        if (options.userId)
            conditions.push(eq(memberships.userId, options.userId));
        if (options.status)
            conditions.push(eq(memberships.status, options.status));
        if (options.cursor) {
            try {
                const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
                if (decoded?.createdAt && decoded?.id) {
                    conditions.push(or(lt(memberships.createdAt, new Date(decoded.createdAt)), and(eq(memberships.createdAt, new Date(decoded.createdAt)), lt(memberships.id, decoded.id))));
                }
            }
            catch {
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
        let nextCursor = null;
        if (hasMore && data.length > 0) {
            const last = data[data.length - 1];
            nextCursor = Buffer.from(JSON.stringify({ createdAt: last.createdAt.toISOString(), id: last.id })).toString('base64url');
        }
        return { data, nextCursor };
    },
    findById: async (id) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(memberships)
            .where(and(eq(memberships.id, id), isNull(memberships.deletedAt)))
            .limit(1);
        return row ?? null;
    },
    findByIds: async (ids) => {
        if (!ids.length)
            return [];
        const db = getDb();
        return db
            .select()
            .from(memberships)
            .where(and(inArray(memberships.id, ids), isNull(memberships.deletedAt)));
    },
    findByUserAndOrganization: async (userId, organizationId) => {
        const db = getDb();
        return db
            .select()
            .from(memberships)
            .where(and(eq(memberships.userId, userId), eq(memberships.organizationId, organizationId), isNull(memberships.deletedAt)));
    },
    findByUserId: async (userId) => {
        const db = getDb();
        return db
            .select()
            .from(memberships)
            .where(and(eq(memberships.userId, userId), isNull(memberships.deletedAt)));
    },
    findByOrganizationId: async (organizationId) => {
        const db = getDb();
        return db
            .select()
            .from(memberships)
            .where(and(eq(memberships.organizationId, organizationId), isNull(memberships.deletedAt)));
    },
    findByCampusId: async (campusId) => {
        const db = getDb();
        return db
            .select()
            .from(memberships)
            .where(and(eq(memberships.campusId, campusId), isNull(memberships.deletedAt)));
    },
    create: async (data) => {
        const db = getDb();
        const [row] = await db.insert(memberships).values(data).returning();
        return row;
    },
    update: async (id, data) => {
        const db = getDb();
        const [row] = await db
            .update(memberships)
            .set({ ...data, updatedAt: new Date() })
            .where(and(eq(memberships.id, id), isNull(memberships.deletedAt)))
            .returning();
        return row ?? null;
    },
    softDelete: async (id, deletedBy) => {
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
