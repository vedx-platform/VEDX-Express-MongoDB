import { storageOperations, StorageOperations } from './storage.operations.js';
import { logger } from '../../shared/observability/index.js';
import { AppError } from '../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../shared/constants/status-codes.js';
import type { StorageStream } from './storage.types.js';
import type {
  PresignedUploadUrlDto,
  ObjectMetadataDto,
  MultipartInitDto,
  UploadPartUrlDto,
  MultipartPartDto,
  CompleteMultipartDto,
  PublicUrlOptionsDto,
  StorageStatsDto,
} from './storage.dto.js';

export class StorageService {
  constructor(private readonly operations: StorageOperations = storageOperations) {}

  async getUploadUrl(key: string, contentType: string): Promise<PresignedUploadUrlDto> {
    try {
      return await this.operations.getUploadUrl(key, contentType);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to get upload URL for key="${key}"`);
      throw new AppError('Failed to generate upload URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async getSignedUrl(key: string, filename: string | null = null): Promise<string> {
    try {
      return await this.operations.getSignedUrl(key, filename);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to get signed URL for key="${key}"`);
      throw new AppError('Failed to generate download URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async getPublicUrl(key: string, options: PublicUrlOptionsDto = {}): Promise<string | null> {
    try {
      return await this.operations.getPublicUrl(key, options);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to get public URL for key="${key}"`);
      throw new AppError('Failed to generate public URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async verifyFileExists(key: string): Promise<boolean> {
    return this.operations.verifyFileExists(key);
  }

  async getFileMetadata(key: string): Promise<ObjectMetadataDto | null> {
    return this.operations.getFileMetadata(key);
  }

  async deleteFile(key: string): Promise<boolean> {
    return this.operations.deleteFile(key);
  }

  async copyFile(sourceKey: string, destKey: string): Promise<boolean> {
    return this.operations.copyFile(sourceKey, destKey);
  }

  async initiateMultipartUpload(key: string, contentType: string): Promise<MultipartInitDto> {
    try {
      return await this.operations.initiateMultipartUpload(key, contentType);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to initiate multipart upload for key="${key}"`);
      throw new AppError('Failed to initiate upload session', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async getUploadPartUrl(
    key: string,
    uploadId: string,
    partNumber: number,
  ): Promise<UploadPartUrlDto> {
    try {
      return await this.operations.getUploadPartUrl(key, uploadId, partNumber);
    } catch (error) {
      logger.error(
        { err: error, key, partNumber },
        `Failed to get multipart upload URL for key="${key}" part=${partNumber}`,
      );
      throw new AppError('Failed to generate part upload URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async completeMultipartUpload(
    key: string,
    uploadId: string,
    parts: MultipartPartDto[],
  ): Promise<CompleteMultipartDto> {
    try {
      return await this.operations.completeMultipartUpload(key, uploadId, parts);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to complete multipart upload for key="${key}"`);
      throw new AppError('Failed to complete upload session', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async abortMultipartUpload(key: string, uploadId: string): Promise<void> {
    try {
      await this.operations.abortMultipartUpload(key, uploadId);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to abort multipart upload for key="${key}"`);
      throw new AppError('Failed to abort upload session', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async getObjectStream(key: string): Promise<StorageStream> {
    try {
      return await this.operations.getObjectStream(key);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to get object stream for key="${key}"`);
      throw new AppError('Failed to open storage file stream', STATUS_CODES.INTERNAL_SERVER_ERROR);
    }
  }

  async uploadBuffer(key: string, buffer: Buffer, contentType: string): Promise<void> {
    try {
      await this.operations.uploadBuffer(key, buffer, contentType);
    } catch (error) {
      logger.error({ err: error, key }, `Failed to upload buffer for key="${key}"`);
      throw new AppError(
        'Failed to upload file buffer to storage',
        STATUS_CODES.INTERNAL_SERVER_ERROR,
      );
    }
  }

  async getStorageStats(): Promise<StorageStatsDto> {
    return this.operations.getStorageStats();
  }
}

export const storageService = new StorageService();
export default storageService;
