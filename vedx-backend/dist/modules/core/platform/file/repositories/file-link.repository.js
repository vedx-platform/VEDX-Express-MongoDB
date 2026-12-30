import { eq, and, sql } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { fileLinks, files } from '../../../../../db/schema/file.schema.js';
export const FileLinkRepository = {
    create: async (data, executor) => {
        const db = executor || getDb();
        const [row] = await db
            .insert(fileLinks)
            .values(data)
            .onConflictDoNothing({
            target: [fileLinks.fileId, fileLinks.resourceType, fileLinks.resourceId, fileLinks.purpose],
        })
            .returning();
        if (row)
            return row;
        // If duplicate was ignored, fetch the existing row
        const [existing] = await db
            .select()
            .from(fileLinks)
            .where(and(eq(fileLinks.fileId, data.fileId), eq(fileLinks.resourceType, data.resourceType), eq(fileLinks.resourceId, data.resourceId), eq(fileLinks.purpose, data.purpose || 'ATTACHMENT')))
            .limit(1);
        return existing;
    },
    createMany: async (items, executor) => {
        if (items.length === 0)
            return [];
        const db = executor || getDb();
        return db
            .insert(fileLinks)
            .values(items)
            .onConflictDoNothing({
            target: [fileLinks.fileId, fileLinks.resourceType, fileLinks.resourceId, fileLinks.purpose],
        })
            .returning();
    },
    findByResource: async (resourceType, resourceId, executor) => {
        const db = executor || getDb();
        const rows = await db
            .select({
            link: fileLinks,
            file: files,
        })
            .from(fileLinks)
            .innerJoin(files, eq(fileLinks.fileId, files.id))
            .where(and(eq(fileLinks.resourceType, resourceType), eq(fileLinks.resourceId, resourceId)))
            .orderBy(fileLinks.sortOrder, fileLinks.createdAt);
        return rows;
    },
    countByResource: async (resourceType, resourceId, executor) => {
        const db = executor || getDb();
        const [result] = await db
            .select({ count: sql `count(*)::int` })
            .from(fileLinks)
            .where(and(eq(fileLinks.resourceType, resourceType), eq(fileLinks.resourceId, resourceId)));
        return result?.count ?? 0;
    },
    findByFileId: async (fileId, executor) => {
        const db = executor || getDb();
        return db.select().from(fileLinks).where(eq(fileLinks.fileId, fileId));
    },
    deleteById: async (id, executor) => {
        const db = executor || getDb();
        const [deleted] = await db.delete(fileLinks).where(eq(fileLinks.id, id)).returning();
        return !!deleted;
    },
    deleteByFileId: async (fileId, executor) => {
        const db = executor || getDb();
        const deleted = await db.delete(fileLinks).where(eq(fileLinks.fileId, fileId)).returning();
        return deleted.length;
    },
};
