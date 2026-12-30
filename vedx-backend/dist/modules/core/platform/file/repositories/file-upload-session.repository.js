import { eq, and, lt, sql } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { fileUploadSessions } from '../../../../../db/schema/file.schema.js';
import { UploadSessionStatus } from '../file.constants.js';
export const FileUploadSessionRepository = {
    create: async (data, executor) => {
        const db = executor || getDb();
        const [created] = await db.insert(fileUploadSessions).values(data).returning();
        return created;
    },
    findById: async (id, executor) => {
        const db = executor || getDb();
        const [row] = await db
            .select()
            .from(fileUploadSessions)
            .where(eq(fileUploadSessions.id, id))
            .limit(1);
        return row ?? null;
    },
    findByIdForUpdate: async (id, executor) => {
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
    countActiveByUser: async (userId, executor) => {
        const db = executor || getDb();
        const [result] = await db
            .select({ count: sql `count(*)::int` })
            .from(fileUploadSessions)
            .where(and(eq(fileUploadSessions.createdBy, userId), eq(fileUploadSessions.status, UploadSessionStatus.ACTIVE)));
        return result?.count ?? 0;
    },
    updateStatus: async (id, status, completedAt, executor) => {
        const db = executor || getDb();
        const [updated] = await db
            .update(fileUploadSessions)
            .set({
            status,
            completedAt: completedAt || (status === UploadSessionStatus.COMPLETED ? new Date() : undefined),
        })
            .where(eq(fileUploadSessions.id, id))
            .returning();
        return updated ?? null;
    },
    findExpiredActive: async (threshold, executor) => {
        const db = executor || getDb();
        return db
            .select()
            .from(fileUploadSessions)
            .where(and(eq(fileUploadSessions.status, UploadSessionStatus.ACTIVE), lt(fileUploadSessions.expiresAt, threshold)));
    },
};
