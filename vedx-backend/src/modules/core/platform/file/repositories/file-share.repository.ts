import { eq, and, isNull, sql } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { fileShares } from '../../../../../db/schema/file.schema.js';
import type { FileShareRow, FileShareInsert } from '../file.types.js';

export const FileShareRepository = {
  createMany: async (items: FileShareInsert[], executor?: any): Promise<FileShareRow[]> => {
    if (items.length === 0) return [];
    const db = executor || getDb();
    return db.insert(fileShares).values(items).returning();
  },

  findActiveShare: async (
    fileId: string,
    recipientUserId: string,
    executor?: any,
  ): Promise<FileShareRow | null> => {
    const db = executor || getDb();
    const [share] = await db
      .select()
      .from(fileShares)
      .where(
        and(
          eq(fileShares.fileId, fileId),
          eq(fileShares.sharedWithUserId, recipientUserId),
          isNull(fileShares.revokedAt),
        ),
      )
      .limit(1);
    return share ?? null;
  },

  countActiveByFile: async (fileId: string, executor?: any): Promise<number> => {
    const db = executor || getDb();
    const [result] = await db
      .select({ count: sql<number>`count(*)::int` })
      .from(fileShares)
      .where(and(eq(fileShares.fileId, fileId), isNull(fileShares.revokedAt)));
    return result?.count ?? 0;
  },

  listActiveByFile: async (fileId: string, executor?: any): Promise<FileShareRow[]> => {
    const db = executor || getDb();
    return db
      .select()
      .from(fileShares)
      .where(and(eq(fileShares.fileId, fileId), isNull(fileShares.revokedAt)))
      .orderBy(fileShares.createdAt);
  },

  listActiveByRecipient: async (
    recipientUserId: string,
    executor?: any,
  ): Promise<FileShareRow[]> => {
    const db = executor || getDb();
    return db
      .select()
      .from(fileShares)
      .where(and(eq(fileShares.sharedWithUserId, recipientUserId), isNull(fileShares.revokedAt)))
      .orderBy(fileShares.createdAt);
  },

  revoke: async (shareId: string, executor?: any): Promise<boolean> => {
    const db = executor || getDb();
    const [revoked] = await db
      .update(fileShares)
      .set({ revokedAt: new Date() })
      .where(and(eq(fileShares.id, shareId), isNull(fileShares.revokedAt)))
      .returning();
    return !!revoked;
  },
};
