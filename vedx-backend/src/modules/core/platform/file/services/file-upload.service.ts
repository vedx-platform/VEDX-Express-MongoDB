import { v4 as uuidv4 } from 'uuid';
import config from '../../../../../config/index.js';
import { storageService } from '../../../../../infrastructure/storage/index.js';
import { enqueueFileProcess } from '../../../../../infrastructure/queue/queues/file-process.queue.js';
import { FileRepository } from '../repositories/file.repository.js';
import { FileAssetRepository } from '../repositories/file-asset.repository.js';
import { FileUploadSessionRepository } from '../repositories/file-upload-session.repository.js';
import { FileQuotaService } from './file-quota.service.js';
import { FileCache } from '../file.cache.js';
import {
  FileStatus,
  UploadSessionStatus,
  AssetType,
  OwnerScope,
  FILE_ABUSE_LIMITS,
  getFileExtensionFromFilename,
  getMimeForExtension,
} from '../file.constants.js';
import { validateUploadInput, resolveFileOwnership, getPurposePolicy } from '../file.policy.js';
import { sanitizeFileName } from '../file.utils.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
import type { AuthContext } from '../file.types.js';

export interface InitiateUploadInput {
  purpose: string;
  originalName: string;
  declaredMimeType?: string;
  sizeBytes: number;
}

export interface InitiateUploadResult {
  sessionId: string;
  fileId: string;
  uploadType: 'SINGLE' | 'MULTIPART';
  uploadUrl: string;
  expiresInSeconds: number;
  headers: Record<string, string>;
}

export interface FinalizeUploadResult {
  fileId: string;
  status: FileStatus;
  totalAccountedSizeBytes: number;
}

export class FileUploadService {
  static async initiateUpload(
    auth: AuthContext,
    input: InitiateUploadInput,
  ): Promise<InitiateUploadResult> {
    // Derive extension and canonical transport MIME type
    const extension = getFileExtensionFromFilename(input.originalName);
    const resolvedMime =
      input.declaredMimeType ||
      (extension ? getMimeForExtension(extension) : 'application/octet-stream');

    // 1. Centralized policy validation (Extension + Size + optional declared MIME)
    const policy = validateUploadInput(
      input.purpose,
      input.sizeBytes,
      input.originalName,
      input.declaredMimeType,
    );

    // 2. Active upload sessions concurrency cap
    const activeSessionsCount = await FileUploadSessionRepository.countActiveByUser(auth.userId);
    if (activeSessionsCount >= FILE_ABUSE_LIMITS.MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER) {
      throw new AppError(
        `Active upload session limit reached (max ${FILE_ABUSE_LIMITS.MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER}). Please complete or cancel existing pending uploads before initiating new ones.`,
        STATUS_CODES.TOO_MANY_REQUESTS,
      );
    }

    // 3. 100% Backend-derived ownership (never trusted from frontend)
    const ownership = resolveFileOwnership(policy, auth);
    const ownerId =
      (ownership.ownerScope === OwnerScope.USER
        ? ownership.ownerUserId
        : ownership.ownerOrganizationId) || '';

    // 4. Atomic quota reservation
    await FileQuotaService.reserve(ownership.ownerScope, ownerId, input.sizeBytes);

    // 5. Generate server-controlled immutable storage key
    const cleanName = sanitizeFileName(input.originalName);
    const storageKey = `uploads/${ownership.ownerScope.toLowerCase()}/${ownerId}/${uuidv4()}-${cleanName}`;

    // 6. Calculate retention expiry if applicable
    const expiresAt = policy.retention.retentionDays
      ? new Date(Date.now() + policy.retention.retentionDays * 24 * 60 * 60 * 1000)
      : null;

    // 7. Create logical File record
    const file = await FileRepository.create({
      originalName: cleanName,
      extension: extension || 'bin',
      mimeType: resolvedMime,
      purpose: policy.purpose,
      ownerScope: ownership.ownerScope,
      ownerUserId: ownership.ownerUserId || null,
      ownerOrganizationId: ownership.ownerOrganizationId || null,
      createdBy: auth.userId,
      status: FileStatus.PENDING_UPLOAD,
      visibility: policy.visibility,
      totalAccountedSizeBytes: 0,
      expiresAt,
    });

    // 8. Determine upload type: if file exceeds 50MB, initialize S3 Multipart Upload
    const isMultipart = input.sizeBytes > 50 * 1024 * 1024;
    let s3UploadId: string | null = null;
    let uploadUrl = '';
    let expiresInSeconds = 900;
    let headers: Record<string, string> = { 'Content-Type': resolvedMime };

    if (isMultipart) {
      const init = await storageService.initiateMultipartUpload(storageKey, resolvedMime);
      s3UploadId = init.uploadId || null;
    } else {
      const presigned = await storageService.getUploadUrl(storageKey, resolvedMime);
      uploadUrl = presigned.url;
      expiresInSeconds = presigned.expiresIn;
      headers = presigned.headers;
    }

    // 9. Create Upload Session record (15 minutes expiry)
    const sessionExpiry = new Date(Date.now() + 15 * 60 * 1000);
    const session = await FileUploadSessionRepository.create({
      fileId: file.id,
      uploadType: isMultipart ? 'MULTIPART' : 'SINGLE',
      s3UploadId,
      storageKey,
      reservedBytes: input.sizeBytes,
      ownerScope: ownership.ownerScope,
      ownerUserId: ownership.ownerUserId || null,
      ownerOrganizationId: ownership.ownerOrganizationId || null,
      status: UploadSessionStatus.ACTIVE,
      expiresAt: sessionExpiry,
      createdBy: auth.userId,
    });

    return {
      sessionId: session.id,
      fileId: file.id,
      uploadType: isMultipart ? 'MULTIPART' : 'SINGLE',
      uploadUrl,
      expiresInSeconds,
      headers,
    };
  }

  static async initiateBulkUpload(
    auth: AuthContext,
    items: InitiateUploadInput[],
  ): Promise<InitiateUploadResult[]> {
    if (items.length === 0) {
      throw new AppError('Items array cannot be empty', STATUS_CODES.BAD_REQUEST);
    }
    if (items.length > FILE_ABUSE_LIMITS.MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER) {
      throw new AppError(
        `Exceeded maximum bulk upload limit of ${FILE_ABUSE_LIMITS.MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER} items per request`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    const currentActive = await FileUploadSessionRepository.countActiveByUser(auth.userId);
    if (currentActive + items.length > FILE_ABUSE_LIMITS.MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER) {
      throw new AppError(
        `Bulk upload exceeds active session capacity. Maximum allowed concurrent sessions is ${FILE_ABUSE_LIMITS.MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER}.`,
        STATUS_CODES.TOO_MANY_REQUESTS,
      );
    }

    const results: InitiateUploadResult[] = [];
    for (const item of items) {
      const res = await this.initiateUpload(auth, item);
      results.push(res);
    }
    return results;
  }

  static async getUploadPartUrl(
    sessionId: string,
    partNumber: number,
    actor: AuthContext,
  ): Promise<{ url: string; partNumber: number; expiresInSeconds: number }> {
    const session = await FileUploadSessionRepository.findById(sessionId);
    if (!session) {
      throw new AppError('Upload session not found', STATUS_CODES.NOT_FOUND);
    }

    if (!actor.isAdmin && session.createdBy !== actor.userId) {
      throw new AppError(
        'Access denied: You do not own this upload session',
        STATUS_CODES.FORBIDDEN,
      );
    }

    if (session.status !== UploadSessionStatus.ACTIVE) {
      throw new AppError(
        `Cannot get part URL for session in '${session.status}' status`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    if (session.uploadType !== 'MULTIPART' || !session.s3UploadId) {
      throw new AppError('Upload session is not a multipart upload', STATUS_CODES.BAD_REQUEST);
    }

    const partInfo = await storageService.getUploadPartUrl(
      session.storageKey,
      session.s3UploadId,
      partNumber,
    );
    return {
      url: partInfo.url,
      partNumber,
      expiresInSeconds: 900,
    };
  }

  static async finalizeUpload(
    sessionId: string,
    actor?: AuthContext,
    parts?: Array<{ partNumber: number; etag: string }>,
  ): Promise<FinalizeUploadResult> {
    const session = await FileUploadSessionRepository.findById(sessionId);
    if (!session) {
      throw new AppError('Upload session not found', STATUS_CODES.NOT_FOUND);
    }

    // Strict ownership verification
    if (actor && !actor.isAdmin && session.createdBy !== actor.userId) {
      throw new AppError(
        'Access denied: You do not own this upload session',
        STATUS_CODES.FORBIDDEN,
      );
    }

    // Idempotent guard: if already completed, return existing status
    if (session.status === UploadSessionStatus.COMPLETED) {
      const existingFile = await FileRepository.findById(session.fileId);
      return {
        fileId: session.fileId,
        status: (existingFile?.status as FileStatus) || FileStatus.PROCESSING,
        totalAccountedSizeBytes: existingFile?.totalAccountedSizeBytes || 0,
      };
    }

    if (session.status !== UploadSessionStatus.ACTIVE) {
      throw new AppError(
        `Cannot complete upload session in '${session.status}' status`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    const ownerId =
      (session.ownerScope === OwnerScope.USER
        ? session.ownerUserId
        : session.ownerOrganizationId) || '';

    // Complete S3 multipart if applicable
    if (session.uploadType === 'MULTIPART') {
      if (!parts || parts.length === 0) {
        throw new AppError(
          'Parts list is required to complete a multipart upload session',
          STATUS_CODES.BAD_REQUEST,
        );
      }
      if (!session.s3UploadId) {
        throw new AppError('Missing S3 upload ID for multipart session', STATUS_CODES.BAD_REQUEST);
      }
      await storageService.completeMultipartUpload(session.storageKey, session.s3UploadId, parts);
    }

    // 1. Verify object exists in S3 and check actual size
    const s3Meta = await storageService.getFileMetadata(session.storageKey);
    if (!s3Meta || !s3Meta.contentLength || s3Meta.contentLength <= 0) {
      throw new AppError(
        'Uploaded file object not found in storage. Ensure upload to storage succeeded before completing.',
        STATUS_CODES.BAD_REQUEST,
      );
    }

    const actualSize = s3Meta.contentLength;

    // 2. Strict policy limit enforcement on actual uploaded bytes
    const file = await FileRepository.findById(session.fileId);
    if (!file) {
      throw new AppError('File record not found during finalization', STATUS_CODES.NOT_FOUND);
    }
    const policy = getPurposePolicy(file.purpose as any);

    if (actualSize < FILE_ABUSE_LIMITS.MIN_FILE_SIZE_BYTES) {
      await storageService.deleteFile(session.storageKey).catch(() => {});
      await FileQuotaService.rollbackReservation(
        session.ownerScope as OwnerScope,
        ownerId,
        session.reservedBytes,
      ).catch(() => {});
      await FileUploadSessionRepository.updateStatus(sessionId, UploadSessionStatus.ABORTED);
      await FileRepository.update(file.id, {
        status: FileStatus.FAILED,
        metadata: { failureReason: 'FILE_EMPTY' },
      });
      throw new AppError('Uploaded file object is empty', STATUS_CODES.BAD_REQUEST);
    }

    if (actualSize > policy.maxSizeBytes) {
      await storageService.deleteFile(session.storageKey).catch(() => {});
      await FileQuotaService.rollbackReservation(
        session.ownerScope as OwnerScope,
        ownerId,
        session.reservedBytes,
      ).catch(() => {});
      await FileUploadSessionRepository.updateStatus(sessionId, UploadSessionStatus.ABORTED);
      await FileRepository.update(file.id, {
        status: FileStatus.FAILED,
        metadata: {
          failureReason: 'EXCEEDED_MAX_SIZE',
          actualSizeBytes: actualSize,
          maxSizeBytes: policy.maxSizeBytes,
        },
      });
      throw new AppError(
        `Uploaded file size (${actualSize} bytes) exceeds maximum allowed size (${policy.maxSizeBytes} bytes) for ${file.purpose}`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    // 3. Commit quota reservation with atomic maxBytes check
    const committedQuota = await FileQuotaService.commit(
      session.ownerScope as OwnerScope,
      ownerId,
      session.reservedBytes,
      actualSize,
    );

    if (!committedQuota) {
      await storageService.deleteFile(session.storageKey).catch(() => {});
      await FileQuotaService.rollbackReservation(
        session.ownerScope as OwnerScope,
        ownerId,
        session.reservedBytes,
      ).catch(() => {});
      await FileUploadSessionRepository.updateStatus(sessionId, UploadSessionStatus.ABORTED);
      await FileRepository.update(file.id, {
        status: FileStatus.FAILED,
        metadata: { failureReason: 'STORAGE_QUOTA_EXCEEDED' },
      });
      throw new AppError(
        `Storage quota exceeded for ${session.ownerScope.toLowerCase()}. Please upgrade storage or free up space.`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    // 4. Insert ORIGINAL asset
    await FileAssetRepository.create({
      fileId: session.fileId,
      assetType: AssetType.ORIGINAL,
      variantName: 'original',
      storageKey: session.storageKey,
      bucket: config.storageBucket,
      provider: config.storageProvider.toUpperCase(),
      mimeType: s3Meta.contentType || 'application/octet-stream',
      sizeBytes: actualSize,
      checksumSha256: s3Meta.etag || null,
      status: 'READY',
    });

    // 5. Update session status
    await FileUploadSessionRepository.updateStatus(sessionId, UploadSessionStatus.COMPLETED);

    // 6. Update file to PROCESSING
    await FileRepository.update(session.fileId, {
      status: FileStatus.PROCESSING,
      totalAccountedSizeBytes: actualSize,
    });

    // 7. Enqueue BullMQ worker for magic bytes sniffing and Sharp derivative generation
    await enqueueFileProcess({
      fileId: file.id,
      storageKey: session.storageKey,
      originalName: file.originalName,
      extension: file.extension,
      mimeType: file.mimeType,
      purpose: file.purpose as any,
      ownerScope: file.ownerScope as OwnerScope,
      ownerId,
    });

    await FileCache.invalidate(file.id);

    return {
      fileId: file.id,
      status: FileStatus.PROCESSING,
      totalAccountedSizeBytes: actualSize,
    };
  }

  static async finalizeBulkUpload(
    sessionIds: string[],
    actor?: AuthContext,
  ): Promise<FinalizeUploadResult[]> {
    return Promise.all(sessionIds.map((id) => this.finalizeUpload(id, actor)));
  }

  static async abortSession(sessionId: string, actor: AuthContext): Promise<void> {
    const session = await FileUploadSessionRepository.findById(sessionId);
    if (!session) {
      throw new AppError('Upload session not found', STATUS_CODES.NOT_FOUND);
    }

    if (!actor.isAdmin && session.createdBy !== actor.userId) {
      throw new AppError(
        'Access denied: You do not own this upload session',
        STATUS_CODES.FORBIDDEN,
      );
    }

    if (session.status !== UploadSessionStatus.ACTIVE) {
      return;
    }

    if (session.uploadType === 'MULTIPART' && session.s3UploadId) {
      await storageService
        .abortMultipartUpload(session.storageKey, session.s3UploadId)
        .catch(() => {});
    } else {
      await storageService.deleteFile(session.storageKey).catch(() => {});
    }

    const ownerId =
      (session.ownerScope === OwnerScope.USER
        ? session.ownerUserId
        : session.ownerOrganizationId) || '';
    if (ownerId && session.reservedBytes > 0) {
      await FileQuotaService.rollbackReservation(
        session.ownerScope as OwnerScope,
        ownerId,
        session.reservedBytes,
      ).catch(() => {});
    }

    await FileUploadSessionRepository.updateStatus(sessionId, UploadSessionStatus.ABORTED);
    await FileRepository.hardDelete(session.fileId).catch(() => {});
  }
}

export default FileUploadService;
