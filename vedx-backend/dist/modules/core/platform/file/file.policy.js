import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import { Permission } from '../../identity/permission/permission.constants.js';
import { FileVisibility, OwnerScope, FilePurpose, FileExtension, getFileExtensionFromFilename, getExtensionForMime, } from './file.constants.js';
export const FILE_PURPOSE_POLICIES = {
    [FilePurpose.USER_AVATAR]: {
        purpose: FilePurpose.USER_AVATAR,
        ownerScope: OwnerScope.USER,
        requiredPermission: Permission.USER_UPDATE,
        allowedExtensions: [
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
        ],
        maxSizeBytes: 2 * 1024 * 1024, // 2MB
        visibility: FileVisibility.PUBLIC,
        processing: {
            generateThumbnails: true,
            variants: [
                { name: 'thumb_150', width: 150, height: 150, format: 'webp', fit: 'cover' },
                { name: 'thumb_300', width: 300, height: 300, format: 'webp', fit: 'cover' },
            ],
            extractDimensions: true,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'User profile avatar picture',
    },
    [FilePurpose.USER_DOCUMENT]: {
        purpose: FilePurpose.USER_DOCUMENT,
        ownerScope: OwnerScope.USER,
        requiredPermission: Permission.USER_UPDATE,
        allowedExtensions: [
            FileExtension.PDF,
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.DOC,
            FileExtension.DOCX,
        ],
        maxSizeBytes: 25 * 1024 * 1024, // 25MB
        visibility: FileVisibility.PRIVATE,
        processing: {
            generateThumbnails: false,
            extractDimensions: false,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'User KYC, identity and verification documents',
    },
    [FilePurpose.ORGANIZATION_LOGO]: {
        purpose: FilePurpose.ORGANIZATION_LOGO,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.ORGANIZATION_UPDATE,
        allowedExtensions: [
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
            FileExtension.SVG,
        ],
        maxSizeBytes: 5 * 1024 * 1024, // 5MB
        visibility: FileVisibility.PUBLIC,
        processing: {
            generateThumbnails: true,
            variants: [
                { name: 'thumb_150', width: 150, height: 150, format: 'webp', fit: 'inside' },
                { name: 'thumb_300', width: 300, height: 300, format: 'webp', fit: 'inside' },
            ],
            extractDimensions: true,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'Organization brand logo',
    },
    [FilePurpose.ORGANIZATION_COVER]: {
        purpose: FilePurpose.ORGANIZATION_COVER,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.ORGANIZATION_UPDATE,
        allowedExtensions: [
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
        ],
        maxSizeBytes: 10 * 1024 * 1024, // 10MB
        visibility: FileVisibility.PUBLIC,
        processing: {
            generateThumbnails: true,
            variants: [{ name: 'banner_1200', width: 1200, height: 400, format: 'webp', fit: 'cover' }],
            extractDimensions: true,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'Organization portal cover banner',
    },
    [FilePurpose.CAMPUS_LOGO]: {
        purpose: FilePurpose.CAMPUS_LOGO,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.CAMPUS_UPDATE,
        allowedExtensions: [
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
            FileExtension.SVG,
        ],
        maxSizeBytes: 5 * 1024 * 1024, // 5MB
        visibility: FileVisibility.PUBLIC,
        processing: {
            generateThumbnails: true,
            variants: [
                { name: 'thumb_150', width: 150, height: 150, format: 'webp', fit: 'inside' },
                { name: 'thumb_300', width: 300, height: 300, format: 'webp', fit: 'inside' },
            ],
            extractDimensions: true,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'Campus institution logo',
    },
    [FilePurpose.CAMPUS_COVER]: {
        purpose: FilePurpose.CAMPUS_COVER,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.CAMPUS_UPDATE,
        allowedExtensions: [
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
        ],
        maxSizeBytes: 10 * 1024 * 1024, // 10MB
        visibility: FileVisibility.PUBLIC,
        processing: {
            generateThumbnails: true,
            variants: [{ name: 'banner_1200', width: 1200, height: 400, format: 'webp', fit: 'cover' }],
            extractDimensions: true,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'Campus header banner',
    },
    [FilePurpose.ACADEMIC_LECTURE_MEDIA]: {
        purpose: FilePurpose.ACADEMIC_LECTURE_MEDIA,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.ACADEMIC_PERIOD_UPDATE,
        allowedExtensions: [
            FileExtension.MP4,
            FileExtension.MOV,
            FileExtension.WEBM,
            FileExtension.PDF,
        ],
        maxSizeBytes: 500 * 1024 * 1024, // 500MB
        visibility: FileVisibility.RESTRICTED,
        processing: {
            generateThumbnails: false,
            extractDimensions: false,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'Academic recorded lecture video or slide deck',
    },
    [FilePurpose.ACADEMIC_STUDY_MATERIAL]: {
        purpose: FilePurpose.ACADEMIC_STUDY_MATERIAL,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.ACADEMIC_PERIOD_UPDATE,
        allowedExtensions: [
            FileExtension.PDF,
            FileExtension.DOC,
            FileExtension.DOCX,
            FileExtension.PPT,
            FileExtension.PPTX,
            FileExtension.XLS,
            FileExtension.XLSX,
            FileExtension.TXT,
        ],
        maxSizeBytes: 100 * 1024 * 1024, // 100MB
        visibility: FileVisibility.RESTRICTED,
        processing: {
            generateThumbnails: false,
            extractDimensions: false,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'Course study material and notes',
    },
    [FilePurpose.ACADEMIC_ASSIGNMENT_BRIEF]: {
        purpose: FilePurpose.ACADEMIC_ASSIGNMENT_BRIEF,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.ACADEMIC_PERIOD_UPDATE,
        allowedExtensions: [
            FileExtension.PDF,
            FileExtension.DOC,
            FileExtension.DOCX,
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
            FileExtension.ZIP,
        ],
        maxSizeBytes: 50 * 1024 * 1024, // 50MB
        visibility: FileVisibility.RESTRICTED,
        processing: {
            generateThumbnails: true,
            variants: [{ name: 'thumb_300', width: 300, height: 300, format: 'webp', fit: 'inside' }],
            extractDimensions: false,
        },
        retention: {
            retentionDays: 3 * 365, // 3 academic years
            autoDeleteExpired: true,
        },
        description: 'Teacher homework or assignment problem brief attachment',
    },
    [FilePurpose.COMMUNICATION_ANNOUNCEMENT]: {
        purpose: FilePurpose.COMMUNICATION_ANNOUNCEMENT,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.ORGANIZATION_UPDATE,
        allowedExtensions: [
            FileExtension.PDF,
            FileExtension.DOC,
            FileExtension.DOCX,
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
        ],
        maxSizeBytes: 25 * 1024 * 1024, // 25MB
        visibility: FileVisibility.RESTRICTED,
        processing: {
            generateThumbnails: true,
            variants: [{ name: 'thumb_300', width: 300, height: 300, format: 'webp', fit: 'inside' }],
            extractDimensions: false,
        },
        retention: {
            retentionDays: 365,
            autoDeleteExpired: true,
        },
        description: 'Notice board announcement attachment',
    },
    [FilePurpose.COMMERCE_PRODUCT_IMAGE]: {
        purpose: FilePurpose.COMMERCE_PRODUCT_IMAGE,
        ownerScope: OwnerScope.ORGANIZATION,
        requiredPermission: Permission.ORGANIZATION_UPDATE,
        allowedExtensions: [
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
        ],
        maxSizeBytes: 5 * 1024 * 1024, // 5MB
        visibility: FileVisibility.PUBLIC,
        processing: {
            generateThumbnails: true,
            variants: [
                { name: 'thumb_300', width: 300, height: 300, format: 'webp', fit: 'inside' },
                { name: 'thumb_800', width: 800, height: 800, format: 'webp', fit: 'inside' },
            ],
            extractDimensions: true,
        },
        retention: {
            retentionDays: null,
            autoDeleteExpired: false,
        },
        description: 'Store/canteen product showcase image',
    },
    [FilePurpose.TEMP_IMPORT_EXPORT]: {
        purpose: FilePurpose.TEMP_IMPORT_EXPORT,
        ownerScope: OwnerScope.USER,
        requiredPermission: Permission.FILE_CREATE,
        allowedExtensions: [FileExtension.XLS, FileExtension.XLSX, FileExtension.TXT],
        maxSizeBytes: 50 * 1024 * 1024, // 50MB
        visibility: FileVisibility.PRIVATE,
        processing: {
            generateThumbnails: false,
            extractDimensions: false,
        },
        retention: {
            retentionDays: 7, // 7 days ephemeral
            autoDeleteExpired: true,
        },
        description: 'Temporary batch data import/export file',
    },
    [FilePurpose.GENERAL_ATTACHMENT]: {
        purpose: FilePurpose.GENERAL_ATTACHMENT,
        ownerScope: OwnerScope.USER,
        requiredPermission: Permission.FILE_CREATE,
        allowedExtensions: [
            FileExtension.PDF,
            FileExtension.DOC,
            FileExtension.DOCX,
            FileExtension.JPG,
            FileExtension.JPEG,
            FileExtension.PNG,
            FileExtension.WEBP,
            FileExtension.ZIP,
        ],
        maxSizeBytes: 20 * 1024 * 1024, // 20MB
        visibility: FileVisibility.PRIVATE,
        processing: {
            generateThumbnails: false,
            extractDimensions: false,
        },
        retention: {
            retentionDays: 365,
            autoDeleteExpired: true,
        },
        description: 'General authenticated user attachment',
    },
};
export function getPurposePolicy(purpose) {
    const policy = FILE_PURPOSE_POLICIES[purpose];
    if (!policy) {
        throw new AppError(`Unsupported file purpose: '${purpose}'`, STATUS_CODES.BAD_REQUEST);
    }
    return policy;
}
export function validateUploadInput(purpose, sizeBytes, originalName, declaredMimeType) {
    const policy = getPurposePolicy(purpose);
    if (sizeBytes <= 0) {
        throw new AppError('File size must be greater than 0 bytes', STATUS_CODES.BAD_REQUEST);
    }
    if (sizeBytes > policy.maxSizeBytes) {
        throw new AppError(`File size (${(sizeBytes / (1024 * 1024)).toFixed(2)} MB) exceeds maximum limit for purpose '${purpose}' (${(policy.maxSizeBytes / (1024 * 1024)).toFixed(2)} MB)`, STATUS_CODES.BAD_REQUEST);
    }
    // 1. Validate file extension from filename
    const ext = getFileExtensionFromFilename(originalName);
    if (!ext || !policy.allowedExtensions.includes(ext)) {
        throw new AppError(`File extension '${ext || 'unknown'}' is not allowed for purpose '${purpose}'. Allowed: ${policy.allowedExtensions.join(', ')}`, STATUS_CODES.BAD_REQUEST);
    }
    // 2. Validate declared MIME type against canonical extension resolution if declared
    if (declaredMimeType) {
        const resolvedExtension = getExtensionForMime(declaredMimeType);
        if (!resolvedExtension || !policy.allowedExtensions.includes(resolvedExtension)) {
            throw new AppError(`MIME type '${declaredMimeType}' is not allowed for purpose '${purpose}'`, STATUS_CODES.BAD_REQUEST);
        }
    }
    return policy;
}
/**
 * 100% Backend-derived ownership: clients NEVER pass ownerScope or ownerId.
 */
export function resolveFileOwnership(policy, auth) {
    if (policy.ownerScope === OwnerScope.USER) {
        return {
            ownerScope: OwnerScope.USER,
            ownerUserId: auth.userId,
        };
    }
    if (policy.ownerScope === OwnerScope.ORGANIZATION) {
        if (!auth.organizationId) {
            throw new AppError(`File purpose '${policy.purpose}' requires active organization context`, STATUS_CODES.FORBIDDEN);
        }
        return {
            ownerScope: OwnerScope.ORGANIZATION,
            ownerOrganizationId: auth.organizationId,
        };
    }
    throw new AppError('Unable to resolve owner scope for purpose', STATUS_CODES.INTERNAL_SERVER_ERROR);
}
