import { FileQuotaRepository } from '../repositories/file-quota.repository.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
export class FileQuotaService {
    static async reserve(ownerScope, ownerId, bytes, executor) {
        const quota = await FileQuotaRepository.reserveQuota(ownerScope, ownerId, bytes, executor);
        if (!quota) {
            throw new AppError(`Storage quota exceeded for ${ownerScope.toLowerCase()}. Please upgrade storage or free up space.`, STATUS_CODES.BAD_REQUEST);
        }
        return quota;
    }
    static async commit(ownerScope, ownerId, reservedBytes, actualBytes, executor) {
        return FileQuotaRepository.commitReservation(ownerScope, ownerId, reservedBytes, actualBytes, executor);
    }
    static async addUsed(ownerScope, ownerId, bytes, executor) {
        return FileQuotaRepository.addUsedBytes(ownerScope, ownerId, bytes, executor);
    }
    static async rollbackReservation(ownerScope, ownerId, reservedBytes, executor) {
        return FileQuotaRepository.releaseReservation(ownerScope, ownerId, reservedBytes, executor);
    }
    static async releaseUsed(ownerScope, ownerId, bytes, executor) {
        return FileQuotaRepository.releaseUsedBytes(ownerScope, ownerId, bytes, executor);
    }
    static async getQuota(ownerScope, ownerId) {
        return FileQuotaRepository.getOrCreate(ownerScope, ownerId);
    }
}
export default FileQuotaService;
