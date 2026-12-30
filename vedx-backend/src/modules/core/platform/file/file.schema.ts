import { z } from 'zod';
import { baseQuerySchema } from '../../../../shared/schemas/base-query.schema.js';
import { OwnerScope, FileVisibility, FileStatus, FilePurpose } from './file.constants.js';

export const FILE_SORT_FIELDS = [
  'createdAt',
  'updatedAt',
  'totalAccountedSizeBytes',
  'originalName',
] as const;

export const fileIdParamSchema = z.object({
  id: z.string().uuid('Invalid file ID format'),
});

export const sessionIdParamSchema = z.object({
  sessionId: z.string().uuid('Invalid session ID format'),
});

export const resourceParamsSchema = z.object({
  resourceType: z.string().min(1, 'Resource type is required'),
  resourceId: z.string().uuid('Invalid resource ID format'),
});

export const shareIdParamSchema = z.object({
  id: z.string().uuid('Invalid file ID format'),
  shareId: z.string().uuid('Invalid share ID format'),
});

export const linkIdParamSchema = z.object({
  id: z.string().uuid('Invalid file ID format'),
  linkId: z.string().uuid('Invalid link ID format'),
});

// Upload Intent: Zero ownerScope/ownerId from client!
export const initiateUploadSchema = z.object({
  purpose: z.enum(FilePurpose, {
    message: 'Invalid or missing file purpose',
  }),
  originalName: z.string().min(1, 'File name is required').max(255),
  declaredMimeType: z.string().optional(),
  sizeBytes: z.number().int().min(1, 'File size must be at least 1 byte'),
});

export const initiateBulkUploadSchema = z.object({
  items: z.array(initiateUploadSchema).min(1).max(5),
});

export const uploadPartParamSchema = z.object({
  sessionId: z.string().uuid('Invalid session ID format'),
  partNumber: z.coerce.number().int().min(1).max(10000),
});

export const completeUploadBodySchema = z.object({
  parts: z
    .array(
      z.object({
        partNumber: z.number().int().min(1),
        etag: z.string().min(1),
      }),
    )
    .optional(),
});

export const completeUploadSchema = z.object({
  sessionId: z.string().uuid('Invalid session ID format').optional(),
});

export const completeBulkUploadSchema = z.object({
  sessionIds: z.array(z.string().uuid('Invalid session ID format')).min(1).max(5),
});

export const publicAssetParamsSchema = z.object({
  id: z.string().uuid('Invalid file ID format'),
  variant: z.string().optional(),
});

export const linkFileSchema = z.object({
  resourceType: z.string().min(1, 'Resource type is required'),
  resourceId: z.string().uuid('Invalid resource ID format'),
  purpose: z.string().default('ATTACHMENT'),
  sortOrder: z.number().int().default(0),
});

export const linkManyFilesSchema = z.object({
  fileIds: z.array(z.string().uuid('Invalid file ID format')).min(1).max(30),
  resourceType: z.string().min(1, 'Resource type is required'),
  resourceId: z.string().uuid('Invalid resource ID format'),
  purpose: z.string().default('ATTACHMENT'),
});

export const shareFileSchema = z.object({
  recipients: z
    .array(
      z.object({
        userId: z.string().uuid('Invalid recipient user ID format'),
        permissionLevel: z.enum(['VIEW', 'DOWNLOAD']).default('VIEW'),
      }),
    )
    .min(1, 'At least one recipient is required')
    .max(20, 'Maximum 20 recipients per share request'),
  expiresAt: z.coerce.date().optional(),
});

export const downloadQuerySchema = z.object({
  variant: z.string().max(50).default('original').optional(),
});

export const ownerParamsSchema = z.object({
  ownerScope: z.enum(OwnerScope),
  ownerId: z.string().uuid('Invalid owner ID format'),
});

export const listFilesSchema = baseQuerySchema.extend({
  status: z.enum(FileStatus).optional(),
  visibility: z.enum(FileVisibility).optional(),
});

export const deleteBulkSchema = z.object({
  fileIds: z.array(z.string().uuid('Invalid file ID format')).min(1).max(50),
});

export type ListFilesQuery = z.infer<typeof listFilesSchema>;
