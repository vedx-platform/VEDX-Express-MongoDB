import { FileRepository } from './repositories/file.repository.js';
import { FileAssetRepository } from './repositories/file-asset.repository.js';
import { FileQuotaService } from './services/file-quota.service.js';
import { FileAccessService } from './services/file-access.service.js';
import { FileCache } from './file.cache.js';
import { enqueueFileDelete } from '../../../../infrastructure/queue/jobs/file-delete.job.js';
import { OwnerScope } from './file.constants.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
export class FileService {
    static async getById(id, actor) {
        const cached = await FileCache.get(id);
        if (cached) {
            const allowed = await FileAccessService.canAccess(cached, actor);
            if (!allowed) {
                throw new AppError('Access denied to file', STATUS_CODES.FORBIDDEN);
            }
            return cached;
        }
        const file = await FileRepository.findById(id);
        if (!file) {
            throw new AppError('File not found', STATUS_CODES.NOT_FOUND);
        }
        const allowed = await FileAccessService.canAccess(file, actor);
        if (!allowed) {
            throw new AppError('Access denied to file', STATUS_CODES.FORBIDDEN);
        }
        await FileCache.set(id, file);
        return file;
    }
    static async delete(id, deletedBy) {
        const file = await FileRepository.findById(id);
        if (!file) {
            throw new AppError('File not found', STATUS_CODES.NOT_FOUND);
        }
        await FileRepository.softDelete(id, deletedBy);
        await FileCache.invalidate(id);
        // Enqueue physical storage deletion of all associated assets
        const assets = await FileAssetRepository.findByFileId(id);
        for (const asset of assets) {
            await enqueueFileDelete(asset.storageKey).catch(() => { });
        }
        const ownerId = (file.ownerScope === OwnerScope.USER ? file.ownerUserId : file.ownerOrganizationId) || '';
        if (ownerId && file.totalAccountedSizeBytes > 0) {
            await FileQuotaService.releaseUsed(file.ownerScope, ownerId, file.totalAccountedSizeBytes).catch(() => { });
        }
    }
    static async deleteBulkFiles(fileIds, userId) {
        for (const id of fileIds) {
            await this.delete(id, userId).catch(() => { });
        }
        return { success: true };
    }
    static async getFilesByOwner(ownerScope, ownerId, options = {}, actor) {
        if (actor && !actor.isAdmin) {
            if (ownerScope === OwnerScope.USER && actor.userId !== ownerId) {
                throw new AppError('Access denied to user files', STATUS_CODES.FORBIDDEN);
            }
            if (ownerScope === OwnerScope.ORGANIZATION && actor.organizationId !== ownerId) {
                throw new AppError('Access denied to organization files', STATUS_CODES.FORBIDDEN);
            }
        }
        return FileRepository.findPaginatedByOwner(ownerScope, ownerId, {
            ...options,
            limit: options.limit ? Number(options.limit) : 20,
        });
    }
    static async getFileStats(userId) {
        const files = await FileRepository.findByOwner(OwnerScope.USER, userId);
        const totalSize = files.reduce((acc, f) => acc + Number(f.totalAccountedSizeBytes || 0), 0);
        return { count: files.length, totalSizeBytes: totalSize };
    }
}
export default FileService;
