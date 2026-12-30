export interface PresignedUploadUrlDto {
  url: string;
  method: string;
  headers: Record<string, string>;
  expiresIn: number;
}

export interface PresignedDownloadOptionsDto {
  expiresIn?: number;
  filename?: string | null;
}

export interface PublicUrlOptionsDto {
  width?: number;
  height?: number;
  fit?: string;
}

export interface ObjectMetadataDto {
  contentLength?: number;
  contentType?: string;
  lastModified?: Date;
  etag?: string;
}

export interface MultipartInitDto {
  uploadId?: string;
}

export interface UploadPartUrlDto {
  url: string;
}

export interface MultipartPartDto {
  partNumber: number;
  etag: string;
}

export interface CompleteMultipartDto {
  location?: string;
}

export interface StorageStatsDto {
  provider: string;
  bucket: string;
  region: string;
  urlExpirySeconds: number;
  hasPublicUrl: boolean;
}
