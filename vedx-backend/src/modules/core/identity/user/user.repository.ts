import { eq, and, isNull, ilike, or, lte, desc, lt, inArray } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import { withTransaction } from '../../../../shared/utils/transaction.util.js';
import {
  users,
  userProfiles,
  userAddresses,
  userEducations,
} from '../../../../db/schema/user.schema.js';
import { UserStatus, Gender } from './user.constants.js';
import type {
  UserRow,
  UserInsert,
  UserUpdate,
  UserProfileRow,
  UserProfileInsert,
  UserProfileUpdate,
  UserAddressRow,
  UserAddressInsert,
  UserEducationRow,
  UserEducationInsert,
  FullUserProfile,
  PaginationCursor,
} from './user.types.js';

export const UserRepository = {
  findById: async (id: string): Promise<UserRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(users)
      .where(and(eq(users.id, id), isNull(users.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByIds: async (ids: string[]): Promise<UserRow[]> => {
    if (ids.length === 0) return [];
    const db = getDb();
    return db
      .select()
      .from(users)
      .where(and(inArray(users.id, ids), isNull(users.deletedAt)));
  },

  findByIdentifier: async (identifier: string): Promise<UserRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(users)
      .where(
        and(
          or(
            eq(users.username, identifier),
            eq(users.phone, identifier),
            eq(users.email, identifier),
          ),
          isNull(users.deletedAt),
        ),
      )
      .limit(1);
    return row ?? null;
  },

  findByUsername: async (username: string): Promise<UserRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(users)
      .where(and(eq(users.username, username), isNull(users.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByEmail: async (email: string): Promise<UserRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(users)
      .where(and(eq(users.email, email), isNull(users.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByPhone: async (phone: string): Promise<UserRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(users)
      .where(and(eq(users.phone, phone), isNull(users.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  findByAadhaarHash: async (aadhaarHash: string): Promise<UserRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(users)
      .where(and(eq(users.aadhaarHash, aadhaarHash), isNull(users.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  create: async (data: UserInsert): Promise<UserRow> => {
    const db = getDb();
    const [row] = await db.insert(users).values(data).returning();
    return row;
  },

  update: async (id: string, data: UserUpdate): Promise<UserRow | null> => {
    const db = getDb();
    const [row] = await db
      .update(users)
      .set({ ...data, updatedAt: new Date() })
      .where(and(eq(users.id, id), isNull(users.deletedAt)))
      .returning();
    return row ?? null;
  },

  softDelete: async (id: string, deletedBy?: string): Promise<boolean> => {
    const db = getDb();
    const [row] = await db
      .update(users)
      .set({
        deletedAt: new Date(),
        status: UserStatus.DELETED,
        updatedBy: deletedBy || null,
        updatedAt: new Date(),
      })
      .where(and(eq(users.id, id), isNull(users.deletedAt)))
      .returning();
    return !!row;
  },

  createWithProfile: async (
    userData: UserInsert,
    profileData?: Omit<UserProfileInsert, 'userId'>,
  ): Promise<UserRow> => {
    return withTransaction(async (tx) => {
      const [user] = await tx.insert(users).values(userData).returning();
      if (profileData) {
        await tx.insert(userProfiles).values({
          userId: user.id,
          ...profileData,
        });
      } else {
        await tx.insert(userProfiles).values({
          userId: user.id,
        });
      }
      return user;
    });
  },

  findFullProfile: async (id: string): Promise<FullUserProfile | null> => {
    const db = getDb();
    const [user] = await db
      .select()
      .from(users)
      .where(and(eq(users.id, id), isNull(users.deletedAt)))
      .limit(1);

    if (!user) return null;

    const [profile] = await db
      .select()
      .from(userProfiles)
      .where(eq(userProfiles.userId, id))
      .limit(1);

    const addresses = await db.select().from(userAddresses).where(eq(userAddresses.userId, id));

    const educations = await db.select().from(userEducations).where(eq(userEducations.userId, id));

    return {
      user,
      profile: profile ?? null,
      addresses,
      educations,
    };
  },

  upsertProfile: async (userId: string, data: UserProfileUpdate): Promise<UserProfileRow> => {
    const db = getDb();
    const [existing] = await db
      .select()
      .from(userProfiles)
      .where(eq(userProfiles.userId, userId))
      .limit(1);

    if (existing) {
      const [updated] = await db
        .update(userProfiles)
        .set({ ...data, updatedAt: new Date() })
        .where(eq(userProfiles.userId, userId))
        .returning();
      return updated;
    } else {
      const [created] = await db
        .insert(userProfiles)
        .values({ userId, ...data })
        .returning();
      return created;
    }
  },

  addAddress: async (data: UserAddressInsert): Promise<UserAddressRow> => {
    const db = getDb();
    const [row] = await db
      .insert(userAddresses)
      .values(data)
      .onConflictDoUpdate({
        target: [userAddresses.userId, userAddresses.type],
        set: {
          line: data.line,
          landmark: data.landmark,
          city: data.city,
          district: data.district,
          state: data.state,
          pincode: data.pincode,
          updatedAt: new Date(),
        },
      })
      .returning();
    return row;
  },

  addEducation: async (data: UserEducationInsert): Promise<UserEducationRow> => {
    const db = getDb();
    const [row] = await db.insert(userEducations).values(data).returning();
    return row;
  },

  findPaginated: async (options: {
    limit?: number;
    cursor?: string | PaginationCursor;
    status?: UserStatus;
    isVerified?: boolean;
    gender?: Gender;
    isPrivate?: boolean;
    search?: string;
  }): Promise<{ data: UserRow[]; nextCursor: string | null }> => {
    const db = getDb();
    const limit = options.limit || 10;
    const conditions = [isNull(users.deletedAt)];

    if (options.status) conditions.push(eq(users.status, options.status));
    if (options.isVerified !== undefined) conditions.push(eq(users.isVerified, options.isVerified));
    if (options.gender) conditions.push(eq(users.gender, options.gender));
    if (options.isPrivate !== undefined) conditions.push(eq(users.isPrivate, options.isPrivate));
    if (options.search) {
      conditions.push(
        or(
          ilike(users.name, `%${options.search}%`),
          ilike(users.username, `%${options.search}%`),
          ilike(users.email, `%${options.search}%`),
        )!,
      );
    }

    let parsedCursor: PaginationCursor | null = null;
    if (options.cursor) {
      if (typeof options.cursor === 'string') {
        try {
          parsedCursor = JSON.parse(Buffer.from(options.cursor, 'base64url').toString('utf8'));
        } catch {
          try {
            parsedCursor = JSON.parse(Buffer.from(options.cursor, 'base64').toString('utf8'));
          } catch {
            // invalid cursor ignored
          }
        }
      } else if (options.cursor.createdAt && options.cursor.id) {
        parsedCursor = options.cursor;
      }
    }

    if (parsedCursor?.createdAt && parsedCursor?.id) {
      conditions.push(
        or(
          lt(users.createdAt, new Date(parsedCursor.createdAt)),
          and(eq(users.createdAt, new Date(parsedCursor.createdAt)), lt(users.id, parsedCursor.id)),
        )!,
      );
    }

    const rows = await db
      .select()
      .from(users)
      .where(and(...conditions))
      .orderBy(desc(users.createdAt), desc(users.id))
      .limit(limit + 1);

    const hasMore = rows.length > limit;
    const data = hasMore ? rows.slice(0, limit) : rows;

    let nextCursor: string | null = null;
    if (hasMore && data.length > 0) {
      const lastItem = data[data.length - 1];
      const cursorObj: PaginationCursor = {
        createdAt: lastItem.createdAt.toISOString(),
        id: lastItem.id,
      };
      nextCursor = Buffer.from(JSON.stringify(cursorObj)).toString('base64url');
    }

    return { data, nextCursor };
  },

  findExpiredSuspendedUsers: async (): Promise<UserRow[]> => {
    const db = getDb();
    const now = new Date();
    return db
      .select()
      .from(users)
      .where(
        and(
          eq(users.status, UserStatus.SUSPENDED),
          lte(users.suspendedUntil, now),
          isNull(users.deletedAt),
        ),
      );
  },
};
