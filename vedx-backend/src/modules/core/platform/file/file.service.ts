import { FileRepository } from './repositories/file.repository.js';
import { FileAssetRepository } from './repositories/file-asset.repository.js';
import { FileQuotaService } from './services/file-quota.service.js';
import { FileAccessService } from './services/file-access.service.js';
import { FileCache } from './file.cache.js';
import { enqueueFileDelete } from '../../../../infrastructure/queue/jobs/file-delete.job.js';
import { OwnerScope, FileStatus } from './file.constants.js';
import { AppError } from '../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { AuthContext, FileRow } from './file.types.js';
import type { ListFilesQuery } from './file.schema.js';

export class FileService {
  static async getById(id: string, actor?: AuthContext): Promise<FileRow> {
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

  static async delete(id: string, deletedBy?: string): Promise<void> {
    const file = await FileRepository.findById(id);
    if (!file) {
      throw new AppError('File not found', STATUS_CODES.NOT_FOUND);
    }

    await FileRepository.softDelete(id, deletedBy);
    await FileCache.invalidate(id);

    // Enqueue physical storage deletion of all associated assets
    const assets = await FileAssetRepository.findByFileId(id);
    for (const asset of assets) {
      await enqueueFileDelete(asset.storageKey).catch(() => {});
    }

    const ownerId =
      (file.ownerScope === OwnerScope.USER ? file.ownerUserId : file.ownerOrganizationId) || '';
    if (ownerId && file.totalAccountedSizeBytes > 0) {
      await FileQuotaService.releaseUsed(
        file.ownerScope as OwnerScope,
        ownerId,
        file.totalAccountedSizeBytes,
      ).catch(() => {});
    }
  }

  static async deleteBulkFiles(fileIds: string[], userId: string): Promise<{ success: boolean }> {
    for (const id of fileIds) {
      await this.delete(id, userId).catch(() => {});
    }
    return { success: true };
  }

  static async getFilesByOwner(
    ownerScope: OwnerScope,
    ownerId: string,
    options: Partial<ListFilesQuery> = {},
    actor?: AuthContext,
  ): Promise<{ data: FileRow[]; nextCursor: string | null }> {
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

  static async getFileStats(userId: string): Promise<{ count: number; totalSizeBytes: number }> {
    const files = await FileRepository.findByOwner(OwnerScope.USER, userId);
    const totalSize = files.reduce((acc, f) => acc + Number(f.totalAccountedSizeBytes || 0), 0);
    return { count: files.length, totalSizeBytes: totalSize };
  }
}

export default FileService;
