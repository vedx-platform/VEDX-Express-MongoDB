export class FileMapper {
    static toDto(file) {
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
            metadata: file.metadata ?? null,
            createdAt: file.createdAt.toISOString(),
            updatedAt: file.updatedAt.toISOString(),
        };
    }
}
