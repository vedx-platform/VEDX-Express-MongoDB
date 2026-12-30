import { eq, and, sql } from 'drizzle-orm';
import { getDb } from '../../../../../bootstrap/database.bootstrap.js';
import { fileStorageQuotas } from '../../../../../db/schema/file.schema.js';
import { OwnerScope } from '../file.constants.js';
import type { FileStorageQuotaRow } from '../file.types.js';

// Default limits if tenant quota row has not been manually provisioned yet
const DEFAULT_USER_QUOTA_BYTES = 5 * 1024 * 1024 * 1024; // 5 GB
const DEFAULT_ORG_QUOTA_BYTES = 50 * 1024 * 1024 * 1024; // 50 GB

export const FileQuotaRepository = {
  getOrCreate: async (
    ownerScope: OwnerScope,
    ownerId: string,
    executor?: any,
  ): Promise<FileStorageQuotaRow> => {
    const db = executor || getDb();
    const [existing] = await db
      .select()
      .from(fileStorageQuotas)
      .where(
        and(eq(fileStorageQuotas.ownerScope, ownerScope), eq(fileStorageQuotas.ownerId, ownerId)),
      )
      .limit(1);

    if (existing) return existing;

    const defaultMax =
      ownerScope === OwnerScope.USER ? DEFAULT_USER_QUOTA_BYTES : DEFAULT_ORG_QUOTA_BYTES;

    const [created] = await db
      .insert(fileStorageQuotas)
      .values({
        ownerScope,
        ownerId,
        maxBytes: defaultMax,
        reservedBytes: 0,
        usedBytes: 0,
      })
      .onConflictDoUpdate({
        target: [fileStorageQuotas.ownerScope, fileStorageQuotas.ownerId],
        set: { updatedAt: new Date() },
      })
      .returning();

    return created;
  },

  reserveQuota: async (
    ownerScope: OwnerScope,
    ownerId: string,
    bytes: number,
    executor?: any,
  ): Promise<FileStorageQuotaRow | null> => {
    const db = executor || getDb();

    // Ensure row exists
    await FileQuotaRepository.getOrCreate(ownerScope, ownerId, db);

    const [updated] = await db
      .update(fileStorageQuotas)
      .set({
        reservedBytes: sql`${fileStorageQuotas.reservedBytes} + ${bytes}`,
        updatedAt: new Date(),
      })
      .where(
        and(
          eq(fileStorageQuotas.ownerScope, ownerScope),
          eq(fileStorageQuotas.ownerId, ownerId),
          sql`${fileStorageQuotas.usedBytes} + ${fileStorageQuotas.reservedBytes} + ${bytes} <= ${fileStorageQuotas.maxBytes}`,
        ),
      )
      .returning();

    return updated ?? null;
  },

  commitReservation: async (
    ownerScope: OwnerScope,
    ownerId: string,
    reservedBytes: number,
    actualBytes: number,
    executor?: any,
  ): Promise<FileStorageQuotaRow | null> => {
    const db = executor || getDb();

    const [updated] = await db
      .update(fileStorageQuotas)
      .set({
        reservedBytes: sql`GREATEST(0, ${fileStorageQuotas.reservedBytes} - ${reservedBytes})`,
        usedBytes: sql`${fileStorageQuotas.usedBytes} + ${actualBytes}`,
        updatedAt: new Date(),
      })
      .where(
        and(
          eq(fileStorageQuotas.ownerScope, ownerScope),
          eq(fileStorageQuotas.ownerId, ownerId),
          sql`${fileStorageQuotas.usedBytes} + ${actualBytes} <= ${fileStorageQuotas.maxBytes}`,
        ),
      )
      .returning();

    return updated ?? null;
  },

  releaseReservation: async (
    ownerScope: OwnerScope,
    ownerId: string,
    reservedBytes: number,
    executor?: any,
  ): Promise<void> => {
    const db = executor || getDb();

    await db
      .update(fileStorageQuotas)
      .set({
        reservedBytes: sql`GREATEST(0, ${fileStorageQuotas.reservedBytes} - ${reservedBytes})`,
        updatedAt: new Date(),
      })
      .where(
        and(eq(fileStorageQuotas.ownerScope, ownerScope), eq(fileStorageQuotas.ownerId, ownerId)),
      );
  },

  releaseUsedBytes: async (
    ownerScope: OwnerScope,
    ownerId: string,
    bytes: number,
    executor?: any,
  ): Promise<void> => {
    const db = executor || getDb();

    await db
      .update(fileStorageQuotas)
      .set({
        usedBytes: sql`GREATEST(0, ${fileStorageQuotas.usedBytes} - ${bytes})`,
        updatedAt: new Date(),
      })
      .where(
        and(eq(fileStorageQuotas.ownerScope, ownerScope), eq(fileStorageQuotas.ownerId, ownerId)),
      );
  },

  addUsedBytes: async (
    ownerScope: OwnerScope,
    ownerId: string,
    bytes: number,
    executor?: any,
  ): Promise<void> => {
    const db = executor || getDb();

    await db
      .update(fileStorageQuotas)
      .set({
        usedBytes: sql`${fileStorageQuotas.usedBytes} + ${bytes}`,
        updatedAt: new Date(),
      })
      .where(
        and(eq(fileStorageQuotas.ownerScope, ownerScope), eq(fileStorageQuotas.ownerId, ownerId)),
      );
  },
};
