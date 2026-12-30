import { Readable } from 'stream';
import { StorageProvider } from './storage.constants.js';
import type {
  PresignedUploadUrlDto,
  ObjectMetadataDto,
  MultipartInitDto,
  UploadPartUrlDto,
  MultipartPartDto,
  CompleteMultipartDto,
  PublicUrlOptionsDto,
} from './storage.dto.js';

export type StorageStream = Readable;

export interface IStorageAdapter {
  getPresignedUploadUrl(
    bucket: string,
    key: string,
    contentType: string,
    expiresIn: number,
  ): Promise<PresignedUploadUrlDto>;

  getPresignedDownloadUrl(
    bucket: string,
    key: string,
    expiresIn: number,
    filename?: string | null,
  ): Promise<string>;

  getPublicUrl(bucket: string, key: string, options?: PublicUrlOptionsDto): Promise<string | null>;

  deleteObject(bucket: string, key: string): Promise<void>;

  headObject(bucket: string, key: string): Promise<ObjectMetadataDto>;

  objectExists(bucket: string, key: string): Promise<boolean>;

  copyObject(
    sourceBucket: string,
    sourceKey: string,
    destBucket: string,
    destKey: string,
  ): Promise<void>;

  initiateMultipartUpload(
    bucket: string,
    key: string,
    contentType: string,
  ): Promise<MultipartInitDto>;

  getUploadPartUrl(
    bucket: string,
    key: string,
    uploadId: string,
    partNumber: number,
    expiresIn: number,
  ): Promise<UploadPartUrlDto>;

  completeMultipartUpload(
    bucket: string,
    key: string,
    uploadId: string,
    parts: MultipartPartDto[],
  ): Promise<CompleteMultipartDto>;

  abortMultipartUpload(bucket: string, key: string, uploadId: string): Promise<void>;

  getObjectStream(bucket: string, key: string): Promise<StorageStream>;
  uploadBuffer(bucket: string, key: string, buffer: Buffer, contentType: string): Promise<void>;
}
