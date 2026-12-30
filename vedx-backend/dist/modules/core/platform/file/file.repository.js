import { eq, and, isNull, inArray, lt } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { files } from '../../../../db/schema/core.schema.js';
import { FileStatus } from './file.constants.js';
export const FileRepository = {
    findById: async (id) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(files)
            .where(and(eq(files.id, id), isNull(files.deletedAt)))
            .limit(1);
        return row ?? null;
    },
    findByKey: async (key) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(files)
            .where(and(eq(files.key, key), isNull(files.deletedAt)))
            .limit(1);
        return row ?? null;
    },
    findByOwner: async (ownerType, ownerId) => {
        const db = getDb();
        return db
            .select()
            .from(files)
            .where(and(eq(files.ownerType, ownerType), eq(files.ownerId, ownerId), isNull(files.deletedAt)));
    },
    findStalePending: async (threshold) => {
        const db = getDb();
        return db
            .select()
            .from(files)
            .where(and(eq(files.status, FileStatus.PENDING), lt(files.createdAt, threshold), isNull(files.deletedAt)));
    },
    findSoftDeletedPastRetention: async (retentionThreshold) => {
        const db = getDb();
        return db.select().from(files).where(lt(files.deletedAt, retentionThreshold));
    },
    create: async (data) => {
        const db = getDb();
        const [row] = await db.insert(files).values(data).returning();
        return row;
    },
    update: async (id, data) => {
        const db = getDb();
        const [row] = await db
            .update(files)
            .set({ ...data, updatedAt: new Date() })
            .where(and(eq(files.id, id), isNull(files.deletedAt)))
            .returning();
        return row ?? null;
    },
    batchUpdateStatus: async (ids, status) => {
        if (ids.length === 0)
            return 0;
        const db = getDb();
        const updated = await db
            .update(files)
            .set({ status, updatedAt: new Date() })
            .where(inArray(files.id, ids))
            .returning();
        return updated.length;
    },
    softDelete: async (id, deletedBy) => {
        const db = getDb();
        const [row] = await db
            .update(files)
            .set({
            deletedAt: new Date(),
            updatedBy: deletedBy || null,
            updatedAt: new Date(),
        })
            .where(and(eq(files.id, id), isNull(files.deletedAt)))
            .returning();
        return !!row;
    },
    softDeleteMany: async (ids, deletedBy) => {
        if (ids.length === 0)
            return 0;
        const db = getDb();
        const rows = await db
            .update(files)
            .set({
            deletedAt: new Date(),
            updatedBy: deletedBy || null,
            updatedAt: new Date(),
        })
            .where(and(inArray(files.id, ids), isNull(files.deletedAt)))
            .returning();
        return rows.length;
    },
    hardDeleteMany: async (ids) => {
        if (ids.length === 0)
            return 0;
        const db = getDb();
        const deleted = await db.delete(files).where(inArray(files.id, ids)).returning();
        return deleted.length;
    },
};
