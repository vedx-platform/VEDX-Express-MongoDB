import { FileQuotaRepository } from '../repositories/file-quota.repository.js';
import { OwnerScope } from '../file.constants.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
import type { FileStorageQuotaRow } from '../file.types.js';

export class FileQuotaService {
  static async reserve(
    ownerScope: OwnerScope,
    ownerId: string,
    bytes: number,
    executor?: any,
  ): Promise<FileStorageQuotaRow> {
    const quota = await FileQuotaRepository.reserveQuota(ownerScope, ownerId, bytes, executor);
    if (!quota) {
      throw new AppError(
        `Storage quota exceeded for ${ownerScope.toLowerCase()}. Please upgrade storage or free up space.`,
        STATUS_CODES.BAD_REQUEST,
      );
    }
    return quota;
  }

  static async commit(
    ownerScope: OwnerScope,
    ownerId: string,
    reservedBytes: number,
    actualBytes: number,
    executor?: any,
  ): Promise<FileStorageQuotaRow | null> {
    return FileQuotaRepository.commitReservation(
      ownerScope,
      ownerId,
      reservedBytes,
      actualBytes,
      executor,
    );
  }

  static async addUsed(
    ownerScope: OwnerScope,
    ownerId: string,
    bytes: number,
    executor?: any,
  ): Promise<void> {
    return FileQuotaRepository.addUsedBytes(ownerScope, ownerId, bytes, executor);
  }

  static async rollbackReservation(
    ownerScope: OwnerScope,
    ownerId: string,
    reservedBytes: number,
    executor?: any,
  ): Promise<void> {
    return FileQuotaRepository.releaseReservation(ownerScope, ownerId, reservedBytes, executor);
  }

  static async releaseUsed(
    ownerScope: OwnerScope,
    ownerId: string,
    bytes: number,
    executor?: any,
  ): Promise<void> {
    return FileQuotaRepository.releaseUsedBytes(ownerScope, ownerId, bytes, executor);
  }

  static async getQuota(ownerScope: OwnerScope, ownerId: string): Promise<FileStorageQuotaRow> {
    return FileQuotaRepository.getOrCreate(ownerScope, ownerId);
  }
}

export default FileQuotaService;
