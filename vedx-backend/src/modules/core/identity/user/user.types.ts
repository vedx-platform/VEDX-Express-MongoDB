import { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import {
  users,
  userProfiles,
  userAddresses,
  userEducations,
} from '../../../../db/schema/user.schema.js';

export type UserRow = InferSelectModel<typeof users>;
export type UserInsert = InferInsertModel<typeof users>;
export type UserUpdate = Partial<Omit<UserInsert, 'id' | 'createdAt'>>;

export type UserProfileRow = InferSelectModel<typeof userProfiles>;
export type UserProfileInsert = InferInsertModel<typeof userProfiles>;
export type UserProfileUpdate = Partial<Omit<UserProfileInsert, 'id' | 'userId' | 'createdAt'>>;

export type UserAddressRow = InferSelectModel<typeof userAddresses>;
export type UserAddressInsert = InferInsertModel<typeof userAddresses>;

export type UserEducationRow = InferSelectModel<typeof userEducations>;
export type UserEducationInsert = InferInsertModel<typeof userEducations>;

export interface FullUserProfile {
  user: UserRow;
  profile: UserProfileRow | null;
  addresses: UserAddressRow[];
  educations: UserEducationRow[];
}

export interface PaginationCursor {
  createdAt: string;
  id: string;
}
