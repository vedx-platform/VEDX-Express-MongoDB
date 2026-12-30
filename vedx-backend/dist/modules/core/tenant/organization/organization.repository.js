import { eq, and, isNull, ilike, or, inArray, desc, lt } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { organizations } from '../../../../db/schema/organization.schema.js';
import { OrganizationStatus } from './organization.constants.js';
export const OrganizationRepository = {
    findById: async (id) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(organizations)
            .where(and(eq(organizations.id, id), isNull(organizations.deletedAt)))
            .limit(1);
        return row ?? null;
    },
    findByIds: async (ids) => {
        if (!ids.length)
            return [];
        const db = getDb();
        return db
            .select()
            .from(organizations)
            .where(and(inArray(organizations.id, ids), isNull(organizations.deletedAt)));
    },
    findByCode: async (code) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(organizations)
            .where(and(eq(organizations.code, code), isNull(organizations.deletedAt)))
            .limit(1);
        return row ?? null;
    },
    findAll: async () => {
        const db = getDb();
        return db.select().from(organizations).where(isNull(organizations.deletedAt));
    },
    findPaginated: async (options) => {
        const db = getDb();
        const limit = options.limit || 20;
        const conditions = [isNull(organizations.deletedAt)];
        if (options.status)
            conditions.push(eq(organizations.status, options.status));
        if (options.type)
            conditions.push(eq(organizations.type, options.type));
        if (options.deliveryMode)
            conditions.push(eq(organizations.deliveryMode, options.deliveryMode));
        if (options.verified !== undefined)
            conditions.push(eq(organizations.verified, options.verified));
        if (options.search) {
            conditions.push(or(ilike(organizations.name, `%${options.search}%`), ilike(organizations.code, `%${options.search}%`)));
        }
        if (options.cursor) {
            try {
                const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
                if (decoded?.createdAt && decoded?.id) {
                    conditions.push(or(lt(organizations.createdAt, new Date(decoded.createdAt)), and(eq(organizations.createdAt, new Date(decoded.createdAt)), lt(organizations.id, decoded.id))));
                }
            }
            catch {
                // Ignore invalid cursor
            }
        }
        const rows = await db
            .select()
            .from(organizations)
            .where(and(...conditions))
            .orderBy(desc(organizations.createdAt), desc(organizations.id))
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
    findMini: async (options) => {
        const db = getDb();
        const limit = options?.limit || 50;
        const conditions = [isNull(organizations.deletedAt)];
        if (options?.ids && options.ids.length > 0) {
            conditions.push(inArray(organizations.id, options.ids));
        }
        if (options?.search) {
            conditions.push(or(ilike(organizations.name, `%${options.search}%`), ilike(organizations.code, `%${options.search}%`)));
        }
        return db
            .select()
            .from(organizations)
            .where(and(...conditions))
            .limit(limit);
    },
    create: async (data) => {
        const db = getDb();
        const [row] = await db.insert(organizations).values(data).returning();
        return row;
    },
    update: async (id, data) => {
        const db = getDb();
        const [row] = await db
            .update(organizations)
            .set({ ...data, updatedAt: new Date() })
            .where(and(eq(organizations.id, id), isNull(organizations.deletedAt)))
            .returning();
        return row ?? null;
    },
    softDelete: async (id, deletedBy) => {
        const db = getDb();
        const [row] = await db
            .update(organizations)
            .set({
            deletedAt: new Date(),
            status: OrganizationStatus.ARCHIVED,
            updatedBy: deletedBy || null,
            updatedAt: new Date(),
        })
            .where(and(eq(organizations.id, id), isNull(organizations.deletedAt)))
            .returning();
        return !!row;
    },
};
