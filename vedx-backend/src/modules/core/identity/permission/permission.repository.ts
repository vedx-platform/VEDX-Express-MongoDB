import { eq, and, isNull, sql } from 'drizzle-orm';
import { getDb } from '../../../../bootstrap/database.bootstrap.js';
import {
  roles,
  permissions,
  type PermissionRow,
  type PermissionInsert,
} from '../../../../db/schema/role.schema.js';
import { memberships } from '../../../../db/schema/organization.schema.js';

export type MembershipRow = typeof memberships.$inferSelect;

export const PermissionRepository = {
  /**
   * Retrieves permissions bitmask for a role from PostgreSQL.
   */
  getRoleBitmask: async (roleId: string): Promise<string | null> => {
    const db = getDb();
    const [row] = await db
      .select({ bitmask: roles.permissionsBitmask })
      .from(roles)
      .where(and(eq(roles.id, roleId), isNull(roles.deletedAt)))
      .limit(1);
    return row?.bitmask ?? null;
  },

  /**
   * Finds a membership by ID from PostgreSQL.
   */
  findMembershipById: async (membershipId: string): Promise<MembershipRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(memberships)
      .where(and(eq(memberships.id, membershipId), isNull(memberships.deletedAt)))
      .limit(1);
    return row ?? null;
  },

  /**
   * Finds user permissions by userId from PostgreSQL.
   */
  findByUserId: async (userId: string): Promise<PermissionRow | null> => {
    const db = getDb();
    const [row] = await db
      .select()
      .from(permissions)
      .where(eq(permissions.userId, userId))
      .limit(1);
    return row ?? null;
  },

  /**
   * Finds user permissions containing a specific membership ID.
   */
  findByMembershipId: async (membershipId: string): Promise<PermissionRow | null> => {
    const db = getDb();
    // 1. Direct lookup via memberships table
    const [membership] = await db
      .select({ userId: memberships.userId })
      .from(memberships)
      .where(eq(memberships.id, membershipId))
      .limit(1);

    if (membership?.userId) {
      return PermissionRepository.findByUserId(membership.userId);
    }

    // 2. Fallback: JSONB containment query
    const [row] = await db
      .select()
      .from(permissions)
      .where(sql`${permissions.memberships} @> ${JSON.stringify([{ membershipId }])}::jsonb`)
      .limit(1);

    return row ?? null;
  },

  /**
   * Creates an initial empty permissions record for a user in PostgreSQL.
   */
  create: async (userId: string): Promise<PermissionRow> => {
    const db = getDb();
    const [row] = await db
      .insert(permissions)
      .values({
        userId,
        global: '0',
        organizationPermissions: {},
        memberships: [],
      })
      .onConflictDoUpdate({
        target: permissions.userId,
        set: { updatedAt: new Date() },
      })
      .returning();
    return row;
  },

  /**
   * Updates a user's permissions in PostgreSQL with Optimistic Concurrency Control.
   */
  update: async (
    userId: string,
    data: Partial<Pick<PermissionInsert, 'global' | 'organizationPermissions' | 'memberships'>>,
    expectedUpdatedAt?: Date,
  ): Promise<PermissionRow | null> => {
    const db = getDb();
    const conditions = [eq(permissions.userId, userId)];
    if (expectedUpdatedAt) {
      conditions.push(eq(permissions.updatedAt, expectedUpdatedAt));
    }

    const [row] = await db
      .update(permissions)
      .set({
        ...data,
        updatedAt: new Date(),
      })
      .where(and(...conditions))
      .returning();
    return row ?? null;
  },

  /**
   * Deletes a user's permissions in PostgreSQL.
   */
  delete: async (userId: string): Promise<boolean> => {
    const db = getDb();
    await db.delete(permissions).where(eq(permissions.userId, userId));
    return true;
  },
};

export default PermissionRepository;
