import config from '../../config/index.js';
import { logger } from '../../shared/observability/index.js';
import { STORAGE_PROTECTED_PREFIXES } from './storage.constants.js';
import { getProvider } from './storage-provider.factory.js';
import type { IStorageAdapter, StorageStream } from './storage.types.js';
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

export class StorageOperations {
  private provider: IStorageAdapter | null = null;

  private async resolveProvider(): Promise<IStorageAdapter> {
    if (!this.provider) {
      this.provider = await getProvider();
    }
    return this.provider;
  }

  get bucket(): string {
    return config.storageBucket;
  }

  get urlExpiry(): number {
    return config.storageSignedUrlExpirySeconds;
  }

  async execute<T>(
    operation: (provider: IStorageAdapter, bucket: string) => Promise<T>,
  ): Promise<T> {
    try {
      const provider = await this.resolveProvider();
      return await operation(provider, this.bucket);
    } catch (error) {
      logger.error({ err: error }, '❌ Storage operation execution failed');
      throw error;
    }
  }

  async getUploadUrl(key: string, contentType: string): Promise<PresignedUploadUrlDto> {
    return this.execute((provider, bucket) =>
      provider.getPresignedUploadUrl(bucket, key, contentType, this.urlExpiry),
    );
  }

  async getSignedUrl(key: string, filename: string | null = null): Promise<string> {
    return this.execute((provider, bucket) =>
      provider.getPresignedDownloadUrl(bucket, key, this.urlExpiry, filename),
    );
  }

  async getPublicUrl(key: string, options: PublicUrlOptionsDto = {}): Promise<string | null> {
    return this.execute((provider, bucket) => provider.getPublicUrl(bucket, key, options));
  }

  async verifyFileExists(key: string): Promise<boolean> {
    try {
      return await this.execute((provider, bucket) => provider.objectExists(bucket, key));
    } catch (error) {
      logger.error({ err: error, key }, `Failed to verify file existence: ${key}`);
      return false;
    }
  }

  async getFileMetadata(key: string): Promise<ObjectMetadataDto | null> {
    try {
      return await this.execute((provider, bucket) => provider.headObject(bucket, key));
    } catch (error) {
      logger.error({ err: error, key }, `Failed to get file metadata: ${key}`);
      return null;
    }
  }

  async deleteFile(key: string): Promise<boolean> {
    if (key && key.startsWith(STORAGE_PROTECTED_PREFIXES.SYSTEM_SEED)) {
      logger.info(`ℹ️ Skipping physical delete for protected seed file key="${key}"`);
      return true;
    }
    try {
      await this.execute((provider, bucket) => provider.deleteObject(bucket, key));
      logger.info(`File deleted from storage: ${key}`);
      return true;
    } catch (error) {
      logger.error({ err: error, key }, `Failed to delete file: ${key}`);
      return false;
    }
  }

  async copyFile(sourceKey: string, destKey: string): Promise<boolean> {
    try {
      await this.execute((provider, bucket) =>
        provider.copyObject(bucket, sourceKey, bucket, destKey),
      );
      logger.info(`File copied: ${sourceKey} -> ${destKey}`);
      return true;
    } catch (error) {
      logger.error(
        { err: error, sourceKey, destKey },
        `Failed to copy file: ${sourceKey} -> ${destKey}`,
      );
      return false;
    }
  }

  async initiateMultipartUpload(key: string, contentType: string): Promise<MultipartInitDto> {
    return this.execute((provider, bucket) =>
      provider.initiateMultipartUpload(bucket, key, contentType),
    );
  }

  async getUploadPartUrl(
    key: string,
    uploadId: string,
    partNumber: number,
  ): Promise<UploadPartUrlDto> {
    return this.execute((provider, bucket) =>
      provider.getUploadPartUrl(bucket, key, uploadId, partNumber, this.urlExpiry),
    );
  }

  async completeMultipartUpload(
    key: string,
    uploadId: string,
    parts: MultipartPartDto[],
  ): Promise<CompleteMultipartDto> {
    return this.execute((provider, bucket) =>
      provider.completeMultipartUpload(bucket, key, uploadId, parts),
    );
  }

  async abortMultipartUpload(key: string, uploadId: string): Promise<void> {
    return this.execute((provider, bucket) => provider.abortMultipartUpload(bucket, key, uploadId));
  }

  async getObjectStream(key: string): Promise<StorageStream> {
    return this.execute((provider, bucket) => provider.getObjectStream(bucket, key));
  }

  async uploadBuffer(key: string, buffer: Buffer, contentType: string): Promise<void> {
    return this.execute((provider, bucket) =>
      provider.uploadBuffer(bucket, key, buffer, contentType),
    );
  }

  async getStorageStats(): Promise<StorageStatsDto> {
    return {
      provider: config.storageProvider.toUpperCase(),
      bucket: config.storageBucket,
      region: config.storageRegion,
      urlExpirySeconds: config.storageSignedUrlExpirySeconds,
      hasPublicUrl: Boolean(config.storagePublicUrl),
    };
  }
}

export const storageOperations = new StorageOperations();
