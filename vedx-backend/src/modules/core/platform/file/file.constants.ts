export enum FileStatus {
  PENDING_UPLOAD = 'PENDING_UPLOAD',
  PROCESSING = 'PROCESSING',
  READY = 'READY',
  FAILED = 'FAILED',
  PENDING_DELETION = 'PENDING_DELETION',
  DELETED = 'DELETED',
}

export enum FileVisibility {
  PUBLIC = 'PUBLIC',
  PRIVATE = 'PRIVATE',
  RESTRICTED = 'RESTRICTED',
}

export enum OwnerScope {
  USER = 'USER',
  ORGANIZATION = 'ORGANIZATION',
}

export enum AssetType {
  ORIGINAL = 'ORIGINAL',
  THUMBNAIL = 'THUMBNAIL',
  VARIANT = 'VARIANT',
}

export enum UploadSessionStatus {
  ACTIVE = 'ACTIVE',
  FINALIZING = 'FINALIZING',
  COMPLETED = 'COMPLETED',
  EXPIRED = 'EXPIRED',
  ABORTED = 'ABORTED',
}

export enum FileProvider {
  R2 = 'R2',
  S3 = 'S3',
  GCP = 'GCP',
}

export enum FilePurpose {
  USER_AVATAR = 'USER_AVATAR',
  USER_DOCUMENT = 'USER_DOCUMENT',
  ORGANIZATION_LOGO = 'ORGANIZATION_LOGO',
  ORGANIZATION_COVER = 'ORGANIZATION_COVER',
  CAMPUS_LOGO = 'CAMPUS_LOGO',
  CAMPUS_COVER = 'CAMPUS_COVER',
  ACADEMIC_LECTURE_MEDIA = 'ACADEMIC_LECTURE_MEDIA',
  ACADEMIC_STUDY_MATERIAL = 'ACADEMIC_STUDY_MATERIAL',
  ACADEMIC_ASSIGNMENT_BRIEF = 'ACADEMIC_ASSIGNMENT_BRIEF',
  COMMUNICATION_ANNOUNCEMENT = 'COMMUNICATION_ANNOUNCEMENT',
  COMMERCE_PRODUCT_IMAGE = 'COMMERCE_PRODUCT_IMAGE',
  TEMP_IMPORT_EXPORT = 'TEMP_IMPORT_EXPORT',
  GENERAL_ATTACHMENT = 'GENERAL_ATTACHMENT',
}

export const FILE_ABUSE_LIMITS = {
  MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER: 5,
  MAX_SHARE_RECIPIENTS_PER_REQUEST: 20,
  MAX_ACTIVE_SHARES_PER_FILE: 100,
  MAX_LINKS_PER_RESOURCE: 30,
  MIN_FILE_SIZE_BYTES: 1,
  SHARP_MAX_INPUT_PIXELS: 40_000_000,
  SHARP_WORKER_TIMEOUT_MS: 30_000,
} as const;

export enum FileExtension {
  // Images
  JPG = 'jpg',
  JPEG = 'jpeg',
  PNG = 'png',
  WEBP = 'webp',
  GIF = 'gif',
  SVG = 'svg',
  BMP = 'bmp',
  TIFF = 'tiff',

  // Documents
  PDF = 'pdf',
  DOC = 'doc',
  DOCX = 'docx',
  XLS = 'xls',
  XLSX = 'xlsx',
  PPT = 'ppt',
  PPTX = 'pptx',
  TXT = 'txt',

  // Videos
  MP4 = 'mp4',
  MOV = 'mov',
  WEBM = 'webm',
  AVI = 'avi',

  // Audio
  MP3 = 'mp3',
  WAV = 'wav',
  OGG = 'ogg',

  // Archives
  ZIP = 'zip',
  RAR = 'rar',
}

export const ExtensionToMimeMap: Record<FileExtension, string> = {
  [FileExtension.JPG]: 'image/jpeg',
  [FileExtension.JPEG]: 'image/jpeg',
  [FileExtension.PNG]: 'image/png',
  [FileExtension.WEBP]: 'image/webp',
  [FileExtension.GIF]: 'image/gif',
  [FileExtension.SVG]: 'image/svg+xml',
  [FileExtension.BMP]: 'image/bmp',
  [FileExtension.TIFF]: 'image/tiff',
  [FileExtension.PDF]: 'application/pdf',
  [FileExtension.DOC]: 'application/msword',
  [FileExtension.DOCX]: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  [FileExtension.XLS]: 'application/vnd.ms-excel',
  [FileExtension.XLSX]: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  [FileExtension.PPT]: 'application/vnd.ms-powerpoint',
  [FileExtension.PPTX]: 'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  [FileExtension.TXT]: 'text/plain',
  [FileExtension.MP4]: 'video/mp4',
  [FileExtension.MOV]: 'video/quicktime',
  [FileExtension.WEBM]: 'video/webm',
  [FileExtension.AVI]: 'video/x-msvideo',
  [FileExtension.MP3]: 'audio/mpeg',
  [FileExtension.WAV]: 'audio/wav',
  [FileExtension.OGG]: 'audio/ogg',
  [FileExtension.ZIP]: 'application/zip',
  [FileExtension.RAR]: 'application/x-rar-compressed',
};

export const MimeToExtensionMap: Record<string, FileExtension> = {
  'image/jpeg': FileExtension.JPG,
  'image/jpg': FileExtension.JPG,
  'image/png': FileExtension.PNG,
  'image/webp': FileExtension.WEBP,
  'image/gif': FileExtension.GIF,
  'image/svg+xml': FileExtension.SVG,
  'image/bmp': FileExtension.BMP,
  'image/tiff': FileExtension.TIFF,
  'application/pdf': FileExtension.PDF,
  'application/msword': FileExtension.DOC,
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document': FileExtension.DOCX,
  'application/vnd.ms-excel': FileExtension.XLS,
  'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': FileExtension.XLSX,
  'application/vnd.ms-powerpoint': FileExtension.PPT,
  'application/vnd.openxmlformats-officedocument.presentationml.presentation': FileExtension.PPTX,
  'text/plain': FileExtension.TXT,
  'video/mp4': FileExtension.MP4,
  'video/quicktime': FileExtension.MOV,
  'video/webm': FileExtension.WEBM,
  'video/x-msvideo': FileExtension.AVI,
  'audio/mpeg': FileExtension.MP3,
  'audio/mp3': FileExtension.MP3,
  'audio/wav': FileExtension.WAV,
  'audio/ogg': FileExtension.OGG,
  'application/zip': FileExtension.ZIP,
  'application/x-zip-compressed': FileExtension.ZIP,
  'application/x-rar-compressed': FileExtension.RAR,
};

export const getFileExtensionFromFilename = (filename: string): FileExtension | null => {
  if (!filename || !filename.includes('.')) return null;
  const ext = filename.split('.').pop()?.toLowerCase();
  if (!ext) return null;
  return Object.values(FileExtension).includes(ext as FileExtension)
    ? (ext as FileExtension)
    : null;
};

export const getExtensionForMime = (mimeType: string): FileExtension | null => {
  return MimeToExtensionMap[mimeType.toLowerCase()] || null;
};

export const getMimeForExtension = (extension: FileExtension): string => {
  return ExtensionToMimeMap[extension] || 'application/octet-stream';
};

export const FILE_CONSTANTS = {
  CACHE_NAMESPACE: 'file',
  CACHE_TTL_SECONDS: 3600,
  DEFAULT_MAX_FILE_SIZE: 50 * 1024 * 1024, // 50MB
  DEFAULT_MAX_BULK_FILES: 20,
} as const;
