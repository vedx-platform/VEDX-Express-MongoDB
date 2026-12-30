import type { InferSelectModel, InferInsertModel } from 'drizzle-orm';
import type {
  files,
  fileAssets,
  fileLinks,
  fileShares,
  fileUploadSessions,
  fileStorageQuotas,
} from '../../../../db/schema/file.schema.js';
import {
  FileStatus,
  FileVisibility,
  OwnerScope,
  FilePurpose,
  AssetType,
  UploadSessionStatus,
  FileProvider,
} from './file.constants.js';

// Table Row Types
export type FileRow = InferSelectModel<typeof files>;
export type File = FileRow;
export type FileInsert = InferInsertModel<typeof files>;
export type FileUpdate = Partial<Omit<FileInsert, 'id' | 'createdAt'>>;

export type FileAssetRow = InferSelectModel<typeof fileAssets>;
export type FileAssetInsert = InferInsertModel<typeof fileAssets>;

export type FileLinkRow = InferSelectModel<typeof fileLinks>;
export type FileLinkInsert = InferInsertModel<typeof fileLinks>;

export type FileShareRow = InferSelectModel<typeof fileShares>;
export type FileShareInsert = InferInsertModel<typeof fileShares>;

export type FileUploadSessionRow = InferSelectModel<typeof fileUploadSessions>;
export type FileUploadSessionInsert = InferInsertModel<typeof fileUploadSessions>;

export type FileStorageQuotaRow = InferSelectModel<typeof fileStorageQuotas>;
export type FileStorageQuotaInsert = InferInsertModel<typeof fileStorageQuotas>;

// Context & Common Types
export interface AuthContext {
  userId: string;
  organizationId?: string;
  campusId?: string;
  role?: string;
  isAdmin?: boolean;
}

export interface ResolvedOwnership {
  ownerScope: OwnerScope;
  ownerUserId?: string;
  ownerOrganizationId?: string;
}

import type { ListFilesQuery } from './file.schema.js';

export type { ListFilesQuery };
