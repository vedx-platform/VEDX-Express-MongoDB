import type { FileRow } from './file.types.js';
import type { FileResponseDto } from './file.dto.js';

export class FileMapper {
  static toDto(file: FileRow): FileResponseDto {
    return {
      id: file.id,
      originalName: file.originalName,
      purpose: file.purpose,
      ownerScope: file.ownerScope,
      ownerUserId: file.ownerUserId,
      ownerOrganizationId: file.ownerOrganizationId,
      status: file.status,
      visibility: file.visibility,
      extension: file.extension,
      mimeType: file.mimeType,
      sizeBytes: Number(file.totalAccountedSizeBytes || 0),
      expiresAt: file.expiresAt ? file.expiresAt.toISOString() : null,
      metadata: (file.metadata as Record<string, unknown>) ?? null,
      createdAt: file.createdAt.toISOString(),
      updatedAt: file.updatedAt.toISOString(),
    };
  }
}
