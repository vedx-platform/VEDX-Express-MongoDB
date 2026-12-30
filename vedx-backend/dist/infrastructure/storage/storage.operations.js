import config from '../../config/index.js';
import { logger } from '../../shared/observability/index.js';
import { STORAGE_PROTECTED_PREFIXES } from './storage.constants.js';
import { getProvider } from './storage-provider.factory.js';
export class StorageOperations {
    provider = null;
    async resolveProvider() {
        if (!this.provider) {
            this.provider = await getProvider();
        }
        return this.provider;
    }
    get bucket() {
        return config.storageBucket;
    }
    get urlExpiry() {
        return config.storageSignedUrlExpirySeconds;
    }
    async execute(operation) {
        try {
            const provider = await this.resolveProvider();
            return await operation(provider, this.bucket);
        }
        catch (error) {
            logger.error({ err: error }, '❌ Storage operation execution failed');
            throw error;
        }
    }
    async getUploadUrl(key, contentType) {
        return this.execute((provider, bucket) => provider.getPresignedUploadUrl(bucket, key, contentType, this.urlExpiry));
    }
    async getSignedUrl(key, filename = null) {
        return this.execute((provider, bucket) => provider.getPresignedDownloadUrl(bucket, key, this.urlExpiry, filename));
    }
    async getPublicUrl(key, options = {}) {
        return this.execute((provider, bucket) => provider.getPublicUrl(bucket, key, options));
    }
    async verifyFileExists(key) {
        try {
            return await this.execute((provider, bucket) => provider.objectExists(bucket, key));
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to verify file existence: ${key}`);
            return false;
        }
    }
    async getFileMetadata(key) {
        try {
            return await this.execute((provider, bucket) => provider.headObject(bucket, key));
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to get file metadata: ${key}`);
            return null;
        }
    }
    async deleteFile(key) {
        if (key && key.startsWith(STORAGE_PROTECTED_PREFIXES.SYSTEM_SEED)) {
            logger.info(`ℹ️ Skipping physical delete for protected seed file key="${key}"`);
            return true;
        }
        try {
            await this.execute((provider, bucket) => provider.deleteObject(bucket, key));
            logger.info(`File deleted from storage: ${key}`);
            return true;
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to delete file: ${key}`);
            return false;
        }
    }
    async copyFile(sourceKey, destKey) {
        try {
            await this.execute((provider, bucket) => provider.copyObject(bucket, sourceKey, bucket, destKey));
            logger.info(`File copied: ${sourceKey} -> ${destKey}`);
            return true;
        }
        catch (error) {
            logger.error({ err: error, sourceKey, destKey }, `Failed to copy file: ${sourceKey} -> ${destKey}`);
            return false;
        }
    }
    async initiateMultipartUpload(key, contentType) {
        return this.execute((provider, bucket) => provider.initiateMultipartUpload(bucket, key, contentType));
    }
    async getUploadPartUrl(key, uploadId, partNumber) {
        return this.execute((provider, bucket) => provider.getUploadPartUrl(bucket, key, uploadId, partNumber, this.urlExpiry));
    }
    async completeMultipartUpload(key, uploadId, parts) {
        return this.execute((provider, bucket) => provider.completeMultipartUpload(bucket, key, uploadId, parts));
    }
    async abortMultipartUpload(key, uploadId) {
        return this.execute((provider, bucket) => provider.abortMultipartUpload(bucket, key, uploadId));
    }
    async getObjectStream(key) {
        return this.execute((provider, bucket) => provider.getObjectStream(bucket, key));
    }
    async uploadBuffer(key, buffer, contentType) {
        return this.execute((provider, bucket) => provider.uploadBuffer(bucket, key, buffer, contentType));
    }
    async getStorageStats() {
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
