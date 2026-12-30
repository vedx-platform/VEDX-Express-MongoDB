import { eq, and, isNull, desc, or, ilike, lt } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { academicPeriods } from '../../../../db/schema/erp.schema.js';
import type { AcademicPeriodRow, AcademicPeriodInsert } from './period.types.js';

export const PeriodRepository = {
  findPaginated: async (options: {
    limit?: number;
    cursor?: string;
    organizationId?: string;
    campusId?: string;
    isCurrent?: boolean;
    search?: string;
  }): Promise<{ data: AcademicPeriodRow[]; nextCursor: string | null }> => {
    const db = getDb();
    const limit = options.limit || 20;
    const conditions = [isNull(academicPeriods.deletedAt)];

    if (options.organizationId)
      conditions.push(eq(academicPeriods.organizationId, options.organizationId));
    if (options.campusId) conditions.push(eq(academicPeriods.campusId, options.campusId));
    if (options.isCurrent !== undefined)
      conditions.push(eq(academicPeriods.isCurrent, options.isCurrent));
    if (options.search) {
      conditions.push(
        or(
          ilike(academicPeriods.name, `%${options.search}%`),
          ilike(academicPeriods.code, `%${options.search}%`),
        )!,
      );
    }
    if (options.cursor) {
      try {
        const decoded = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
        if (decoded?.createdAt && decoded?.id) {
          conditions.push(
            or(
              lt(academicPeriods.createdAt, new Date(decoded.createdAt)),
              and(
                eq(academicPeriods.createdAt, new Date(decoded.createdAt)),
                lt(academicPeriods.id, decoded.id),
              ),
            )!,
          );
        }
      } catch {
        // ignore invalid cursor
      }
    }

    const rows = await db
      .select()
      .from(academicPeriods)
      .where(and(...conditions))
      .orderBy(desc(academicPeriods.createdAt), desc(academicPeriods.id))
      .limit(limit + 1);

    const hasMore = rows.length > limit;
    const data = hasMore ? rows.slice(0, limit) : rows;

    let nextCursor: string | null = null;
    if (hasMore && data.length > 0) {
      const last = data[data.length - 1];
      nextCursor = Buffer.from(
        JSON.stringify({ createdAt: last.createdAt.toISOString(), id: last.id }),
      ).toString('base64url');
    }

    return { data, nextCursor };
  },

  findById: async (id: string): Promise<AcademicPeriodRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(academicPeriods)
      .where(and(eq(academicPeriods.id, id), isNull(academicPeriods.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByOrganizationId: async (organizationId: string): Promise<AcademicPeriodRow[]> => {
    const db = getDb();
    return db
      .select()
      .from(academicPeriods)
      .where(
        and(eq(academicPeriods.organizationId, organizationId), isNull(academicPeriods.deletedAt)),
      );
  },

  create: async (data: AcademicPeriodInsert): Promise<AcademicPeriodRow> => {
    const db = getDb();
    const [row] = await db.insert(academicPeriods).values(data).returning();
    return row;
  },

  update: async (
    id: string,
    data: Partial<AcademicPeriodInsert>,
  ): Promise<AcademicPeriodRow | null> => {
    const db = getDb();
    const [row] = await db
      .update(academicPeriods)
      .set({ ...data, updatedAt: new Date() })
      .where(and(eq(academicPeriods.id, id), isNull(academicPeriods.deletedAt)))
      .returning();
    return row ?? null;
  },

  softDelete: async (id: string, deletedBy?: string): Promise<boolean> => {
    const db = getDb();
    const [row] = await db
      .update(academicPeriods)
      .set({
        deletedAt: new Date(),
        updatedBy: deletedBy || null,
        updatedAt: new Date(),
      })
      .where(and(eq(academicPeriods.id, id), isNull(academicPeriods.deletedAt)))
      .returning();
    return !!row;
  },
};
