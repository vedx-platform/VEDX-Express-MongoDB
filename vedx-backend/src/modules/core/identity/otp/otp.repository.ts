import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { otpLogs } from '../../../../db/schema/otp.schema.js';
import type { OtpLogRow, OtpLogInsert } from './otp.types.js';
import { eq, and, desc } from 'drizzle-orm';

export const OtpRepository = {
  logOtp: async (data: OtpLogInsert): Promise<OtpLogRow> => {
    const db = getDb();
    const [row] = await db.insert(otpLogs).values(data).returning();
    return row;
  },

  updateStatus: async (
    id: string,
    status: string,
    verifiedAt?: Date,
    attempts?: number,
  ): Promise<void> => {
    const db = getDb();
    const updateData: any = { status };
    if (verifiedAt) updateData.verifiedAt = verifiedAt;
    if (attempts !== undefined) updateData.attempts = attempts;
    await db.update(otpLogs).set(updateData).where(eq(otpLogs.id, id));
  },

  findLatest: async (phone: string, purpose: string): Promise<OtpLogRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(otpLogs)
      .where(and(eq(otpLogs.phone, phone), eq(otpLogs.purpose, purpose as any)))
      .orderBy(desc(otpLogs.createdAt))
      .limit(1);
    return row || null;
  },
};
