import { storageOperations } from './storage.operations.js';
import { logger } from '../../shared/observability/index.js';
import { AppError } from '../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../shared/constants/status-codes.js';
export class StorageService {
    operations;
    constructor(operations = storageOperations) {
        this.operations = operations;
    }
    async getUploadUrl(key, contentType) {
        try {
            return await this.operations.getUploadUrl(key, contentType);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to get upload URL for key="${key}"`);
            throw new AppError('Failed to generate upload URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async getSignedUrl(key, filename = null) {
        try {
            return await this.operations.getSignedUrl(key, filename);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to get signed URL for key="${key}"`);
            throw new AppError('Failed to generate download URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async getPublicUrl(key, options = {}) {
        try {
            return await this.operations.getPublicUrl(key, options);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to get public URL for key="${key}"`);
            throw new AppError('Failed to generate public URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async verifyFileExists(key) {
        return this.operations.verifyFileExists(key);
    }
    async getFileMetadata(key) {
        return this.operations.getFileMetadata(key);
    }
    async deleteFile(key) {
        return this.operations.deleteFile(key);
    }
    async copyFile(sourceKey, destKey) {
        return this.operations.copyFile(sourceKey, destKey);
    }
    async initiateMultipartUpload(key, contentType) {
        try {
            return await this.operations.initiateMultipartUpload(key, contentType);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to initiate multipart upload for key="${key}"`);
            throw new AppError('Failed to initiate upload session', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async getUploadPartUrl(key, uploadId, partNumber) {
        try {
            return await this.operations.getUploadPartUrl(key, uploadId, partNumber);
        }
        catch (error) {
            logger.error({ err: error, key, partNumber }, `Failed to get multipart upload URL for key="${key}" part=${partNumber}`);
            throw new AppError('Failed to generate part upload URL', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async completeMultipartUpload(key, uploadId, parts) {
        try {
            return await this.operations.completeMultipartUpload(key, uploadId, parts);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to complete multipart upload for key="${key}"`);
            throw new AppError('Failed to complete upload session', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async abortMultipartUpload(key, uploadId) {
        try {
            await this.operations.abortMultipartUpload(key, uploadId);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to abort multipart upload for key="${key}"`);
            throw new AppError('Failed to abort upload session', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async getObjectStream(key) {
        try {
            return await this.operations.getObjectStream(key);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to get object stream for key="${key}"`);
            throw new AppError('Failed to open storage file stream', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async uploadBuffer(key, buffer, contentType) {
        try {
            await this.operations.uploadBuffer(key, buffer, contentType);
        }
        catch (error) {
            logger.error({ err: error, key }, `Failed to upload buffer for key="${key}"`);
            throw new AppError('Failed to upload file buffer to storage', STATUS_CODES.INTERNAL_SERVER_ERROR);
        }
    }
    async getStorageStats() {
        return this.operations.getStorageStats();
    }
}
export const storageService = new StorageService();
export default storageService;
