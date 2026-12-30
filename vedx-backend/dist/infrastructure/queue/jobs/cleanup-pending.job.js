// src/infrastructure/queue/jobs/cleanup-pending.job.ts
import { runFileCleanupJob } from '../../../modules/core/platform/file/index.js';
import { logger } from '../../../shared/observability/index.js';
/**
 * Reaps abandoned upload sessions, unlinked draft files, and retention-expired files.
 */
export async function cleanupStalePendingFiles() {
    try {
        const result = await runFileCleanupJob();
        return result.expiredSessions + result.unlinkedDrafts + result.retentionExpired;
    }
    catch (error) {
        logger.error({ err: error }, '❌ Failed to clean up stale pending files');
        return 0;
    }
}
