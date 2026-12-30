import { storageService } from '../../../../../infrastructure/storage/index.js';
import { FileRepository } from '../repositories/file.repository.js';
import { FileAssetRepository } from '../repositories/file-asset.repository.js';
import { FileShareRepository } from '../repositories/file-share.repository.js';
import { FileLinkRepository } from '../repositories/file-link.repository.js';
import { FileCache } from '../file.cache.js';
import { FileVisibility, OwnerScope } from '../file.constants.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
export class FileAccessService {
    /**
     * Multi-tier access authorization resolver.
     */
    static async canAccess(file, actor, requiredMode = 'VIEW') {
        // 1. Public files are accessible to all
        if (file.visibility === FileVisibility.PUBLIC) {
            return true;
        }
        if (!actor?.userId) {
            return false;
        }
        // 2. Super admin override
        if (actor.isAdmin || actor.role === 'SUPER_ADMIN') {
            return true;
        }
        // 3. Owner Access
        if (file.ownerScope === OwnerScope.USER && file.ownerUserId === actor.userId) {
            return true;
        }
        if (file.ownerScope === OwnerScope.ORGANIZATION &&
            file.ownerOrganizationId &&
            actor.organizationId &&
            file.ownerOrganizationId === actor.organizationId) {
            return true;
        }
        // 4. Named User Share Grant
        const activeShare = await FileShareRepository.findActiveShare(file.id, actor.userId);
        if (activeShare) {
            if (activeShare.expiresAt && new Date(activeShare.expiresAt) < new Date()) {
                return false;
            }
            if (requiredMode === 'DOWNLOAD' && activeShare.permissionLevel === 'VIEW') {
                return false;
            }
            return true;
        }
        // 5. Linked Resource Read Access (e.g. user enrolled in the course or resource)
        const links = await FileLinkRepository.findByFileId(file.id);
        if (links.length > 0) {
            // In VEDX, files linked to institutional resources are accessible to active members of the tenant
            if (actor.organizationId && file.ownerOrganizationId === actor.organizationId) {
                return true;
            }
        }
        return false;
    }
    static async getDownloadUrl(fileId, variantName = 'original', actor) {
        let file = await FileCache.get(fileId);
        if (!file) {
            file = await FileRepository.findById(fileId);
            if (!file) {
                throw new AppError('File not found', STATUS_CODES.NOT_FOUND);
            }
            await FileCache.set(fileId, file);
        }
        const hasAccess = await this.canAccess(file, actor, 'DOWNLOAD');
        if (!hasAccess) {
            throw new AppError('Access denied to file', STATUS_CODES.FORBIDDEN);
        }
        // Resolve specific physical asset variant (or fallback to original)
        let asset = await FileAssetRepository.findByFileAndVariant(fileId, variantName);
        if (!asset && variantName !== 'original') {
            asset = await FileAssetRepository.findByFileAndVariant(fileId, 'original');
        }
        if (!asset) {
            throw new AppError('Storage asset object not found for file', STATUS_CODES.NOT_FOUND);
        }
        const signedUrl = await storageService.getSignedUrl(asset.storageKey, file.originalName);
        return {
            url: signedUrl,
            expiresInSeconds: 300,
            variant: asset.variantName,
        };
    }
    static async getPreviewUrl(fileId, variantName = 'thumb_300', actor) {
        return this.getDownloadUrl(fileId, variantName, actor);
    }
    static async getPublicAsset(fileId, variantName = 'original') {
        let file = await FileCache.get(fileId);
        if (!file) {
            file = await FileRepository.findById(fileId);
            if (!file) {
                throw new AppError('File not found', STATUS_CODES.NOT_FOUND);
            }
            await FileCache.set(fileId, file);
        }
        if (file.visibility !== FileVisibility.PUBLIC) {
            throw new AppError('File is not publicly accessible', STATUS_CODES.FORBIDDEN);
        }
        let asset = await FileAssetRepository.findByFileAndVariant(fileId, variantName);
        if (!asset && variantName !== 'original') {
            asset = await FileAssetRepository.findByFileAndVariant(fileId, 'original');
        }
        if (!asset) {
            throw new AppError('Storage asset object not found for file', STATUS_CODES.NOT_FOUND);
        }
        let publicUrl = await storageService.getPublicUrl(asset.storageKey);
        if (!publicUrl) {
            publicUrl = await storageService.getSignedUrl(asset.storageKey, file.originalName);
        }
        return {
            url: publicUrl,
            mimeType: asset.mimeType,
        };
    }
}
export default FileAccessService;
