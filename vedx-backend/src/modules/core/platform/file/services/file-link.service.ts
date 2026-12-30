import { FileLinkRepository } from '../repositories/file-link.repository.js';
import { FileRepository } from '../repositories/file.repository.js';
import { FileAccessService } from './file-access.service.js';
import { FileStatus, FILE_ABUSE_LIMITS } from '../file.constants.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
import type { AuthContext, FileLinkRow } from '../file.types.js';

export class FileLinkService {
  static async linkFile(
    fileId: string,
    resourceType: string,
    resourceId: string,
    purpose: string = 'ATTACHMENT',
    sortOrder: number = 0,
    actor?: AuthContext,
  ): Promise<FileLinkRow> {
    const file = await FileRepository.findById(fileId);
    if (!file) {
      throw new AppError('File not found', STATUS_CODES.NOT_FOUND);
    }

    if (file.status !== FileStatus.READY && file.status !== FileStatus.PROCESSING) {
      throw new AppError(`Cannot link file in '${file.status}' status`, STATUS_CODES.BAD_REQUEST);
    }

    // Abuse defense: Cap total links per resource
    const existingCount = await FileLinkRepository.countByResource(resourceType, resourceId);
    if (existingCount >= FILE_ABUSE_LIMITS.MAX_LINKS_PER_RESOURCE) {
      throw new AppError(
        `Resource attachment limit reached (max ${FILE_ABUSE_LIMITS.MAX_LINKS_PER_RESOURCE} attachments per resource)`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    const link = await FileLinkRepository.create({
      fileId,
      resourceType,
      resourceId,
      purpose,
      sortOrder,
      createdBy: actor?.userId || null,
    });

    return link;
  }

  static async linkMany(
    fileIds: string[],
    resourceType: string,
    resourceId: string,
    purpose: string = 'ATTACHMENT',
    actor?: AuthContext,
  ): Promise<FileLinkRow[]> {
    if (fileIds.length === 0) return [];

    const existingCount = await FileLinkRepository.countByResource(resourceType, resourceId);
    if (existingCount + fileIds.length > FILE_ABUSE_LIMITS.MAX_LINKS_PER_RESOURCE) {
      throw new AppError(
        `Cannot attach ${fileIds.length} files. Resource attachment limit is ${FILE_ABUSE_LIMITS.MAX_LINKS_PER_RESOURCE}.`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    const links: FileLinkRow[] = [];
    for (let i = 0; i < fileIds.length; i++) {
      const link = await this.linkFile(fileIds[i], resourceType, resourceId, purpose, i, actor);
      links.push(link);
    }
    return links;
  }

  static async unlinkFile(linkId: string, actor?: AuthContext): Promise<boolean> {
    return FileLinkRepository.deleteById(linkId);
  }

  static async listFilesForResource(
    resourceType: string,
    resourceId: string,
    actor?: AuthContext,
  ): Promise<any[]> {
    const rows = await FileLinkRepository.findByResource(resourceType, resourceId);
    return Promise.all(
      rows.map(async ({ link, file }) => {
        let previewUrl: string | null = null;
        try {
          const access = await FileAccessService.getDownloadUrl(file.id, 'original', actor);
          previewUrl = access.url;
        } catch {
          // If actor cannot access file, omit signed URL
        }

        return {
          linkId: link.id,
          fileId: file.id,
          originalName: file.originalName,
          extension: file.extension,
          mimeType: file.mimeType,
          sizeBytes: file.totalAccountedSizeBytes,
          purpose: link.purpose,
          sortOrder: link.sortOrder,
          previewUrl,
          createdAt: link.createdAt,
        };
      }),
    );
  }
}

export default FileLinkService;
