import {
  S3Client,
  PutObjectCommand,
  GetObjectCommand,
  DeleteObjectCommand,
  HeadObjectCommand,
  CopyObjectCommand,
  CreateMultipartUploadCommand,
  UploadPartCommand,
  CompleteMultipartUploadCommand,
  AbortMultipartUploadCommand,
} from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import config from '../../config/index.js';
import { logger } from '../../shared/observability/index.js';
import { StorageProvider } from './storage.constants.js';
import type { IStorageAdapter, StorageStream } from './storage.types.js';
import type {
  PresignedUploadUrlDto,
  ObjectMetadataDto,
  MultipartInitDto,
  UploadPartUrlDto,
  MultipartPartDto,
  CompleteMultipartDto,
  PublicUrlOptionsDto,
} from './storage.dto.js';

export class S3CompatibleAdapter implements IStorageAdapter {
  private readonly client: S3Client;

  constructor() {
    let endpoint = config.storageEndpoint;
    let forcePathStyle = config.storageForcePathStyle;
    let region = config.storageRegion;

    // Encapsulate provider-specific nuances cleanly inside adapter
    if (config.storageProvider === StorageProvider.GCP) {
      endpoint = endpoint || 'https://storage.googleapis.com';
      forcePathStyle = true;
      region = region || 'auto';
    } else if (config.storageProvider === StorageProvider.R2) {
      region = region || 'auto';
      forcePathStyle = false;
    } else {
      // Standard AWS S3
      region = region || 'us-east-1';
      forcePathStyle = forcePathStyle ?? false;
    }

    this.client = new S3Client({
      endpoint: endpoint || undefined,
      region,
      credentials: {
        accessKeyId: config.storageAccessKey,
        secretAccessKey: config.storageSecretKey,
      },
      forcePathStyle,
    });
  }

  private resolveBucket(bucket?: string): string {
    return bucket || config.storageBucket;
  }

  async getPresignedUploadUrl(
    bucket: string,
    key: string,
    contentType: string,
    expiresIn: number,
  ): Promise<PresignedUploadUrlDto> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new PutObjectCommand({
      Bucket: activeBucket,
      Key: key,
      ContentType: contentType,
    });

    const url = await getSignedUrl(this.client, command, { expiresIn });
    return {
      url,
      method: 'PUT',
      headers: { 'Content-Type': contentType },
      expiresIn,
    };
  }

  async getPresignedDownloadUrl(
    bucket: string,
    key: string,
    expiresIn: number,
    filename: string | null = null,
  ): Promise<string> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new GetObjectCommand({
      Bucket: activeBucket,
      Key: key,
      ResponseContentDisposition: filename
        ? `attachment; filename="${encodeURIComponent(filename)}"`
        : undefined,
    });

    return await getSignedUrl(this.client, command, { expiresIn });
  }

  async getPublicUrl(
    bucket: string,
    key: string,
    options: PublicUrlOptionsDto = {},
  ): Promise<string | null> {
    const activeBucket = this.resolveBucket(bucket);
    const cleanKey = key.replace(/^\/+/, '');

    // 1. Direct configured public URL
    if (config.storagePublicUrl) {
      const base = config.storagePublicUrl.replace(/\/+$/, '');
      const pathWithBucket = `${base}/${activeBucket}/${cleanKey}`;

      if (options.width || options.height) {
        const params = new URLSearchParams();
        if (options.width) params.set('w', options.width.toString());
        if (options.height) params.set('h', options.height.toString());
        if (options.fit) params.set('fit', options.fit);
        return `${pathWithBucket}?${params.toString()}`;
      }
      return pathWithBucket;
    }

    // 2. Cloudflare R2 / AWS S3 / GCP fallbacks
    if (config.storageProvider === StorageProvider.R2) {
      const command = new GetObjectCommand({
        Bucket: activeBucket,
        Key: key,
      });
      return await getSignedUrl(this.client, command, {
        expiresIn: config.storageSignedUrlExpirySeconds,
      });
    }

    if (config.storageProvider === StorageProvider.GCP) {
      const gcpEndpoint = config.storageEndpoint || 'https://storage.googleapis.com';
      return `${gcpEndpoint}/${activeBucket}/${cleanKey}`;
    }

    // Standard AWS S3
    const region = config.storageRegion || 'us-east-1';
    return `https://${activeBucket}.s3.${region}.amazonaws.com/${cleanKey}`;
  }

  async deleteObject(bucket: string, key: string): Promise<void> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new DeleteObjectCommand({
      Bucket: activeBucket,
      Key: key,
    });

    await this.client.send(command);
    logger.debug(`Deleted object: ${key} from ${activeBucket}`);
  }

  async headObject(bucket: string, key: string): Promise<ObjectMetadataDto> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new HeadObjectCommand({
      Bucket: activeBucket,
      Key: key,
    });

    const res = await this.client.send(command);
    return {
      contentLength: res.ContentLength,
      contentType: res.ContentType,
      lastModified: res.LastModified,
      etag: res.ETag,
    };
  }

  async objectExists(bucket: string, key: string): Promise<boolean> {
    try {
      await this.headObject(bucket, key);
      return true;
    } catch (error: any) {
      if (error?.name === 'NotFound' || error?.$metadata?.httpStatusCode === 404) {
        return false;
      }
      throw error;
    }
  }

  async copyObject(
    sourceBucket: string,
    sourceKey: string,
    destBucket: string,
    destKey: string,
  ): Promise<void> {
    const fromBucket = this.resolveBucket(sourceBucket);
    const toBucket = this.resolveBucket(destBucket);

    const command = new CopyObjectCommand({
      CopySource: `${fromBucket}/${sourceKey}`,
      Bucket: toBucket,
      Key: destKey,
    });

    await this.client.send(command);
    logger.debug(`Copied ${sourceKey} to ${destKey}`);
  }

  async initiateMultipartUpload(
    bucket: string,
    key: string,
    contentType: string,
  ): Promise<MultipartInitDto> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new CreateMultipartUploadCommand({
      Bucket: activeBucket,
      Key: key,
      ContentType: contentType,
    });

    const res = await this.client.send(command);
    return { uploadId: res.UploadId };
  }

  async getUploadPartUrl(
    bucket: string,
    key: string,
    uploadId: string,
    partNumber: number,
    expiresIn: number,
  ): Promise<UploadPartUrlDto> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new UploadPartCommand({
      Bucket: activeBucket,
      Key: key,
      UploadId: uploadId,
      PartNumber: partNumber,
    });

    const url = await getSignedUrl(this.client, command, { expiresIn });
    return { url };
  }

  async completeMultipartUpload(
    bucket: string,
    key: string,
    uploadId: string,
    parts: MultipartPartDto[],
  ): Promise<CompleteMultipartDto> {
    const activeBucket = this.resolveBucket(bucket);
    const sortedParts = [...parts]
      .sort((a, b) => a.partNumber - b.partNumber)
      .map((p) => ({
        PartNumber: p.partNumber,
        ETag: p.etag,
      }));

    const command = new CompleteMultipartUploadCommand({
      Bucket: activeBucket,
      Key: key,
      UploadId: uploadId,
      MultipartUpload: { Parts: sortedParts },
    });

    const res = await this.client.send(command);
    return { location: res.Location };
  }

  async abortMultipartUpload(bucket: string, key: string, uploadId: string): Promise<void> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new AbortMultipartUploadCommand({
      Bucket: activeBucket,
      Key: key,
      UploadId: uploadId,
    });

    await this.client.send(command);
    logger.debug(`Aborted multipart upload: ${uploadId}`);
  }

  async getObjectStream(bucket: string, key: string): Promise<StorageStream> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new GetObjectCommand({
      Bucket: activeBucket,
      Key: key,
    });

    const res = await this.client.send(command);
    if (!res.Body) {
      throw new Error(`Failed to retrieve object stream for key: ${key}`);
    }
    return res.Body as StorageStream;
  }

  async uploadBuffer(
    bucket: string,
    key: string,
    buffer: Buffer,
    contentType: string,
  ): Promise<void> {
    const activeBucket = this.resolveBucket(bucket);
    const command = new PutObjectCommand({
      Bucket: activeBucket,
      Key: key,
      Body: buffer,
      ContentType: contentType,
    });

    await this.client.send(command);
    logger.debug(`Uploaded buffer: ${key} to ${activeBucket} (${buffer.length} bytes)`);
  }
}
