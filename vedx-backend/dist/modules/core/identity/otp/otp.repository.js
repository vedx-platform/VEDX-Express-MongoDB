import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { otpLogs } from '../../../../db/schema/otp.schema.js';
import { eq, and, desc } from 'drizzle-orm';
export const OtpRepository = {
    logOtp: async (data) => {
        const db = getDb();
        const [row] = await db.insert(otpLogs).values(data).returning();
        return row;
    },
    updateStatus: async (id, status, verifiedAt, attempts) => {
        const db = getDb();
        const updateData = { status };
        if (verifiedAt)
            updateData.verifiedAt = verifiedAt;
        if (attempts !== undefined)
            updateData.attempts = attempts;
        await db.update(otpLogs).set(updateData).where(eq(otpLogs.id, id));
    },
    findLatest: async (phone, purpose) => {
        const db = getDb();
        const [row] = await db
            .select()
            .from(otpLogs)
            .where(and(eq(otpLogs.phone, phone), eq(otpLogs.purpose, purpose)))
            .orderBy(desc(otpLogs.createdAt))
            .limit(1);
        return row || null;
    },
};
