import { eq, and, lt, sql } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { fileUploadSessions } from '../../../../../db/schema/file.schema.js';
import { UploadSessionStatus } from '../file.constants.js';
import type { FileUploadSessionRow, FileUploadSessionInsert } from '../file.types.js';

export const FileUploadSessionRepository = {
  create: async (data: FileUploadSessionInsert, executor?: any): Promise<FileUploadSessionRow> => {
    const db = executor || getDb();
    const [created] = await db.insert(fileUploadSessions).values(data).returning();
    return created;
  },

  findById: async (id: string, executor?: any): Promise<FileUploadSessionRow | null> => {
    const db = executor || getDb();
    const [row] = await db
      .select()
      .from(fileUploadSessions)
      .where(eq(fileUploadSessions.id, id))
      .limit(1);
    return row ?? null;
  },

  findByIdForUpdate: async (id: string, executor?: any): Promise<FileUploadSessionRow | null> => {
    const db = executor || getDb();
    // In Drizzle PostgreSQL: .for('update')
    const [row] = await db
      .select()
      .from(fileUploadSessions)
      .where(eq(fileUploadSessions.id, id))
      .for('update')
      .limit(1);
    return row ?? null;
  },

  countActiveByUser: async (userId: string, executor?: any): Promise<number> => {
    const db = executor || getDb();
    const [result] = await db
      .select({ count: sql<number>`count(*)::int` })
      .from(fileUploadSessions)
      .where(
        and(
          eq(fileUploadSessions.createdBy, userId),
          eq(fileUploadSessions.status, UploadSessionStatus.ACTIVE),
        ),
      );
    return result?.count ?? 0;
  },

  updateStatus: async (
    id: string,
    status: UploadSessionStatus,
    completedAt?: Date,
    executor?: any,
  ): Promise<FileUploadSessionRow | null> => {
    const db = executor || getDb();
    const [updated] = await db
      .update(fileUploadSessions)
      .set({
        status,
        completedAt:
          completedAt || (status === UploadSessionStatus.COMPLETED ? new Date() : undefined),
      })
      .where(eq(fileUploadSessions.id, id))
      .returning();
    return updated ?? null;
  },

  findExpiredActive: async (threshold: Date, executor?: any): Promise<FileUploadSessionRow[]> => {
    const db = executor || getDb();
    return db
      .select()
      .from(fileUploadSessions)
      .where(
        and(
          eq(fileUploadSessions.status, UploadSessionStatus.ACTIVE),
          lt(fileUploadSessions.expiresAt, threshold),
        ),
      );
  },
};
