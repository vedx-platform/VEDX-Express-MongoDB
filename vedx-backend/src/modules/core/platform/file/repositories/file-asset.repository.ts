import { eq, and } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { fileAssets } from '../../../../../db/schema/file.schema.js';
import type { FileAssetRow, FileAssetInsert } from '../file.types.js';

export const FileAssetRepository = {
  create: async (data: FileAssetInsert, executor?: any): Promise<FileAssetRow> => {
    const db = executor || getDb();
    const [created] = await db.insert(fileAssets).values(data).returning();
    return created;
  },

  findByFileId: async (fileId: string, executor?: any): Promise<FileAssetRow[]> => {
    const db = executor || getDb();
    return db.select().from(fileAssets).where(eq(fileAssets.fileId, fileId));
  },

  findByFileAndVariant: async (
    fileId: string,
    variantName: string,
    executor?: any,
  ): Promise<FileAssetRow | null> => {
    const db = executor || getDb();
    const [row] = await db
      .select()
      .from(fileAssets)
      .where(and(eq(fileAssets.fileId, fileId), eq(fileAssets.variantName, variantName)))
      .limit(1);
    return row ?? null;
  },

  deleteByFileId: async (fileId: string, executor?: any): Promise<FileAssetRow[]> => {
    const db = executor || getDb();
    return db.delete(fileAssets).where(eq(fileAssets.fileId, fileId)).returning();
  },
};
