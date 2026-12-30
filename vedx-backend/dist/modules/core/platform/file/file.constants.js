export var FileStatus;
(function (FileStatus) {
    FileStatus["PENDING_UPLOAD"] = "PENDING_UPLOAD";
    FileStatus["PROCESSING"] = "PROCESSING";
    FileStatus["READY"] = "READY";
    FileStatus["FAILED"] = "FAILED";
    FileStatus["PENDING_DELETION"] = "PENDING_DELETION";
    FileStatus["DELETED"] = "DELETED";
})(FileStatus || (FileStatus = {}));
export var FileVisibility;
(function (FileVisibility) {
    FileVisibility["PUBLIC"] = "PUBLIC";
    FileVisibility["PRIVATE"] = "PRIVATE";
    FileVisibility["RESTRICTED"] = "RESTRICTED";
})(FileVisibility || (FileVisibility = {}));
export var OwnerScope;
(function (OwnerScope) {
    OwnerScope["USER"] = "USER";
    OwnerScope["ORGANIZATION"] = "ORGANIZATION";
})(OwnerScope || (OwnerScope = {}));
export var AssetType;
(function (AssetType) {
    AssetType["ORIGINAL"] = "ORIGINAL";
    AssetType["THUMBNAIL"] = "THUMBNAIL";
    AssetType["VARIANT"] = "VARIANT";
})(AssetType || (AssetType = {}));
export var UploadSessionStatus;
(function (UploadSessionStatus) {
    UploadSessionStatus["ACTIVE"] = "ACTIVE";
    UploadSessionStatus["FINALIZING"] = "FINALIZING";
    UploadSessionStatus["COMPLETED"] = "COMPLETED";
    UploadSessionStatus["EXPIRED"] = "EXPIRED";
    UploadSessionStatus["ABORTED"] = "ABORTED";
})(UploadSessionStatus || (UploadSessionStatus = {}));
export var FileProvider;
(function (FileProvider) {
    FileProvider["R2"] = "R2";
    FileProvider["S3"] = "S3";
    FileProvider["GCP"] = "GCP";
})(FileProvider || (FileProvider = {}));
export var FilePurpose;
(function (FilePurpose) {
    FilePurpose["USER_AVATAR"] = "USER_AVATAR";
    FilePurpose["USER_DOCUMENT"] = "USER_DOCUMENT";
    FilePurpose["ORGANIZATION_LOGO"] = "ORGANIZATION_LOGO";
    FilePurpose["ORGANIZATION_COVER"] = "ORGANIZATION_COVER";
    FilePurpose["CAMPUS_LOGO"] = "CAMPUS_LOGO";
    FilePurpose["CAMPUS_COVER"] = "CAMPUS_COVER";
    FilePurpose["ACADEMIC_LECTURE_MEDIA"] = "ACADEMIC_LECTURE_MEDIA";
    FilePurpose["ACADEMIC_STUDY_MATERIAL"] = "ACADEMIC_STUDY_MATERIAL";
    FilePurpose["ACADEMIC_ASSIGNMENT_BRIEF"] = "ACADEMIC_ASSIGNMENT_BRIEF";
    FilePurpose["COMMUNICATION_ANNOUNCEMENT"] = "COMMUNICATION_ANNOUNCEMENT";
    FilePurpose["COMMERCE_PRODUCT_IMAGE"] = "COMMERCE_PRODUCT_IMAGE";
    FilePurpose["TEMP_IMPORT_EXPORT"] = "TEMP_IMPORT_EXPORT";
    FilePurpose["GENERAL_ATTACHMENT"] = "GENERAL_ATTACHMENT";
})(FilePurpose || (FilePurpose = {}));
export const FILE_ABUSE_LIMITS = {
    MAX_ACTIVE_UPLOAD_SESSIONS_PER_USER: 5,
    MAX_SHARE_RECIPIENTS_PER_REQUEST: 20,
    MAX_ACTIVE_SHARES_PER_FILE: 100,
    MAX_LINKS_PER_RESOURCE: 30,
    MIN_FILE_SIZE_BYTES: 1,
    SHARP_MAX_INPUT_PIXELS: 40_000_000,
    SHARP_WORKER_TIMEOUT_MS: 30_000,
};
export var FileExtension;
(function (FileExtension) {
    // Images
    FileExtension["JPG"] = "jpg";
    FileExtension["JPEG"] = "jpeg";
    FileExtension["PNG"] = "png";
    FileExtension["WEBP"] = "webp";
    FileExtension["GIF"] = "gif";
    FileExtension["SVG"] = "svg";
    FileExtension["BMP"] = "bmp";
    FileExtension["TIFF"] = "tiff";
    // Documents
    FileExtension["PDF"] = "pdf";
    FileExtension["DOC"] = "doc";
    FileExtension["DOCX"] = "docx";
    FileExtension["XLS"] = "xls";
    FileExtension["XLSX"] = "xlsx";
    FileExtension["PPT"] = "ppt";
    FileExtension["PPTX"] = "pptx";
    FileExtension["TXT"] = "txt";
    // Videos
    FileExtension["MP4"] = "mp4";
    FileExtension["MOV"] = "mov";
    FileExtension["WEBM"] = "webm";
    FileExtension["AVI"] = "avi";
    // Audio
    FileExtension["MP3"] = "mp3";
    FileExtension["WAV"] = "wav";
    FileExtension["OGG"] = "ogg";
    // Archives
    FileExtension["ZIP"] = "zip";
    FileExtension["RAR"] = "rar";
})(FileExtension || (FileExtension = {}));
export const ExtensionToMimeMap = {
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
export const MimeToExtensionMap = {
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
export const getFileExtensionFromFilename = (filename) => {
    if (!filename || !filename.includes('.'))
        return null;
    const ext = filename.split('.').pop()?.toLowerCase();
    if (!ext)
        return null;
    return Object.values(FileExtension).includes(ext)
        ? ext
        : null;
};
export const getExtensionForMime = (mimeType) => {
    return MimeToExtensionMap[mimeType.toLowerCase()] || null;
};
export const getMimeForExtension = (extension) => {
    return ExtensionToMimeMap[extension] || 'application/octet-stream';
};
export const FILE_CONSTANTS = {
    CACHE_NAMESPACE: 'file',
    CACHE_TTL_SECONDS: 3600,
    DEFAULT_MAX_FILE_SIZE: 50 * 1024 * 1024, // 50MB
    DEFAULT_MAX_BULK_FILES: 20,
};
