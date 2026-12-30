import { FileUploadSessionRepository } from '../repositories/file-upload-session.repository.js';
import { FileRepository } from '../repositories/file.repository.js';
import { FileAssetRepository } from '../repositories/file-asset.repository.js';
import { FileQuotaService } from '../services/file-quota.service.js';
import { storageService } from '../../../../../infrastructure/storage/index.js';
import { enqueueFileDelete } from '../../../../../infrastructure/queue/jobs/file-delete.job.js';
import { logger } from '../../../../../shared/observability/index.js';
import { UploadSessionStatus, OwnerScope } from '../file.constants.js';
/**
 * Reaps abandoned upload sessions, unlinked draft files, and retention-expired files.
 */
export async function runFileCleanupJob() {
    const now = new Date();
    let expiredSessionsCount = 0;
    let unlinkedDraftsCount = 0;
    let retentionExpiredCount = 0;
    try {
        // 1. Expire stale upload sessions
        const expiredSessions = await FileUploadSessionRepository.findExpiredActive(now);
        for (const session of expiredSessions) {
            try {
                if (session.uploadType === 'MULTIPART' && session.s3UploadId) {
                    await storageService
                        .abortMultipartUpload(session.storageKey, session.s3UploadId)
                        .catch(() => { });
                }
                else {
                    await storageService.deleteFile(session.storageKey).catch(() => { });
                }
                const ownerId = (session.ownerScope === OwnerScope.USER
                    ? session.ownerUserId
                    : session.ownerOrganizationId) || '';
                if (ownerId && session.reservedBytes > 0) {
                    await FileQuotaService.rollbackReservation(session.ownerScope, ownerId, session.reservedBytes).catch(() => { });
                }
                await FileUploadSessionRepository.updateStatus(session.id, UploadSessionStatus.EXPIRED);
                await FileRepository.hardDelete(session.fileId).catch(() => { });
                expiredSessionsCount++;
            }
            catch (sessErr) {
                logger.error({ sessErr, sessionId: session.id }, 'Error cleaning up expired upload session');
            }
        }
        // 2. Reclaim unlinked drafts (created > 24 hours ago, READY, with 0 file_links)
        const draftThreshold = new Date(Date.now() - 24 * 60 * 60 * 1000);
        const unlinkedDrafts = await FileRepository.findUnlinkedDrafts(draftThreshold);
        for (const file of unlinkedDrafts) {
            try {
                const assets = await FileAssetRepository.findByFileId(file.id);
                for (const asset of assets) {
                    await enqueueFileDelete(asset.storageKey).catch(() => { });
                }
                const ownerId = (file.ownerScope === OwnerScope.USER ? file.ownerUserId : file.ownerOrganizationId) || '';
                if (ownerId && file.totalAccountedSizeBytes > 0) {
                    await FileQuotaService.releaseUsed(file.ownerScope, ownerId, file.totalAccountedSizeBytes).catch(() => { });
                }
                await FileRepository.softDelete(file.id, 'SYSTEM_DRAFT_REAPER');
                unlinkedDraftsCount++;
            }
            catch (draftErr) {
                logger.error({ draftErr, fileId: file.id }, 'Error cleaning up unlinked draft file');
            }
        }
        // 3. Reclaim retention-expired files
        const expiredRetention = await FileRepository.findRetentionExpired(now);
        for (const file of expiredRetention) {
            try {
                const assets = await FileAssetRepository.findByFileId(file.id);
                for (const asset of assets) {
                    await enqueueFileDelete(asset.storageKey).catch(() => { });
                }
                const ownerId = (file.ownerScope === OwnerScope.USER ? file.ownerUserId : file.ownerOrganizationId) || '';
                if (ownerId && file.totalAccountedSizeBytes > 0) {
                    await FileQuotaService.releaseUsed(file.ownerScope, ownerId, file.totalAccountedSizeBytes).catch(() => { });
                }
                await FileRepository.softDelete(file.id, 'SYSTEM_RETENTION_REAPER');
                retentionExpiredCount++;
            }
            catch (retErr) {
                logger.error({ retErr, fileId: file.id }, 'Error cleaning up retention expired file');
            }
        }
        logger.info({ expiredSessionsCount, unlinkedDraftsCount, retentionExpiredCount }, '🧹 File cleanup job completed successfully');
    }
    catch (err) {
        logger.error({ err }, '❌ Error running file cleanup job');
    }
    return {
        expiredSessions: expiredSessionsCount,
        unlinkedDrafts: unlinkedDraftsCount,
        retentionExpired: retentionExpiredCount,
    };
}
