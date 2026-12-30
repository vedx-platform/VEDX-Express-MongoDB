import { eq, and } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { fileAssets } from '../../../../../db/schema/file.schema.js';
export const FileAssetRepository = {
    create: async (data, executor) => {
        const db = executor || getDb();
        const [created] = await db.insert(fileAssets).values(data).returning();
        return created;
    },
    findByFileId: async (fileId, executor) => {
        const db = executor || getDb();
        return db.select().from(fileAssets).where(eq(fileAssets.fileId, fileId));
    },
    findByFileAndVariant: async (fileId, variantName, executor) => {
        const db = executor || getDb();
        const [row] = await db
            .select()
            .from(fileAssets)
            .where(and(eq(fileAssets.fileId, fileId), eq(fileAssets.variantName, variantName)))
            .limit(1);
        return row ?? null;
    },
    deleteByFileId: async (fileId, executor) => {
        const db = executor || getDb();
        return db.delete(fileAssets).where(eq(fileAssets.fileId, fileId)).returning();
    },
};
