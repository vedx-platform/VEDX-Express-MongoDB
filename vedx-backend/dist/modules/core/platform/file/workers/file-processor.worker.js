import { Worker } from 'bullmq';
import sharp from 'sharp';
import config from '../../../../../config/index.js';
import { createQueueRedisConnection } from '../../../../../infrastructure/queue/queue.config.js';
import { FILE_PROCESS_QUEUE_NAME, } from '../../../../../infrastructure/queue/queues/file-process.queue.js';
import { storageService } from '../../../../../infrastructure/storage/index.js';
import { logger, instrumentWorker } from '../../../../../shared/observability/index.js';
import { FileRepository } from '../repositories/file.repository.js';
import { FileAssetRepository } from '../repositories/file-asset.repository.js';
import { FileQuotaService } from '../services/file-quota.service.js';
import { FileCache } from '../file.cache.js';
import { FileStatus, AssetType, FILE_ABUSE_LIMITS, getMimeForExtension, } from '../file.constants.js';
import { getPurposePolicy } from '../file.policy.js';
import { sniffExtensionFromBuffer, sanitizeSvgContent } from '../file.utils.js';
let fileProcessWorker = null;
async function readHeaderChunk(readable, maxBytes = 4096) {
    const chunks = [];
    let totalRead = 0;
    try {
        for await (const chunk of readable) {
            const buf = Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk);
            chunks.push(buf);
            totalRead += buf.length;
            if (totalRead >= maxBytes) {
                break;
            }
        }
    }
    finally {
        if (typeof readable.destroy === 'function') {
            readable.destroy();
        }
    }
    const combined = Buffer.concat(chunks);
    return combined.length > maxBytes ? combined.subarray(0, maxBytes) : combined;
}
async function streamToBuffer(readable) {
    const chunks = [];
    for await (const chunk of readable) {
        chunks.push(Buffer.isBuffer(chunk) ? chunk : Buffer.from(chunk));
    }
    return Buffer.concat(chunks);
}
export const startFileProcessWorker = () => {
    if (fileProcessWorker)
        return fileProcessWorker;
    logger.info('👷 Starting BullMQ File Process Worker...');
    fileProcessWorker = new Worker(FILE_PROCESS_QUEUE_NAME, async (job) => {
        const { fileId, storageKey, extension, mimeType, purpose, ownerScope, ownerId } = job.data;
        logger.info({ jobId: job.id, fileId, purpose }, `🔍 Processing file [${fileId}]...`);
        const file = await FileRepository.findById(fileId);
        if (!file) {
            logger.warn({ fileId }, 'File record not found during processing');
            return;
        }
        const policy = getPurposePolicy(purpose);
        try {
            // 1. Download stream and verify magic bytes
            // Memory-safe: for non-images (e.g. 2GB videos, large docs), read only 4KB header chunk
            const isImage = mimeType.startsWith('image/');
            let fullBuffer = null;
            let headerBuffer;
            if (isImage) {
                const stream = await storageService.getObjectStream(storageKey);
                fullBuffer = await streamToBuffer(stream);
                headerBuffer = fullBuffer.subarray(0, Math.min(fullBuffer.length, 4096));
            }
            else {
                const stream = await storageService.getObjectStream(storageKey);
                headerBuffer = await readHeaderChunk(stream, 4096);
            }
            const detectedExtension = sniffExtensionFromBuffer(headerBuffer);
            // Disallow dangerous executables / MIME mismatches / extension spoofing
            if (detectedExtension) {
                const isAllowedExtension = policy.allowedExtensions.includes(detectedExtension);
                const isImageExtension = ['jpg', 'jpeg', 'png', 'webp', 'gif', 'svg', 'bmp', 'tiff'].includes(detectedExtension);
                const isDeclaredImage = mimeType.startsWith('image/');
                if (!isAllowedExtension || (isDeclaredImage && !isImageExtension)) {
                    logger.warn({ fileId, mimeType, detectedExtension }, '🚨 FILE_SPOOF_ATTEMPT detected! Aborting file.');
                    await FileRepository.update(fileId, {
                        status: FileStatus.FAILED,
                        metadata: {
                            ...(file.metadata || {}),
                            failureReason: 'EXTENSION_NOT_ALLOWED',
                        },
                    });
                    await storageService.deleteFile(storageKey).catch(() => { });
                    await FileQuotaService.releaseUsed(ownerScope, ownerId, file.totalAccountedSizeBytes);
                    await FileCache.invalidate(fileId);
                    return;
                }
            }
            let derivativeTotalBytes = 0;
            let originalWidth;
            let originalHeight;
            // 2. Image Processing & Variant Generation
            if (mimeType.startsWith('image/') &&
                mimeType !== 'image/svg+xml' &&
                policy.processing.generateThumbnails &&
                policy.processing.variants?.length &&
                fullBuffer) {
                try {
                    // Guard against decompression bombs / pixel flood
                    const image = sharp(fullBuffer, {
                        limitInputPixels: FILE_ABUSE_LIMITS.SHARP_MAX_INPUT_PIXELS,
                        sequentialRead: true,
                    });
                    const imageMeta = await image.metadata();
                    originalWidth = imageMeta.width;
                    originalHeight = imageMeta.height;
                    for (const variant of policy.processing.variants) {
                        const variantBuffer = await sharp(fullBuffer, {
                            limitInputPixels: FILE_ABUSE_LIMITS.SHARP_MAX_INPUT_PIXELS,
                            sequentialRead: true,
                        })
                            .resize({
                            width: variant.width,
                            height: variant.height,
                            fit: variant.fit,
                        })
                            .webp({ quality: 82 })
                            .toBuffer();
                        const variantKey = `${storageKey}_${variant.name}.webp`;
                        await storageService.uploadBuffer(variantKey, variantBuffer, 'image/webp');
                        await FileAssetRepository.create({
                            fileId,
                            assetType: AssetType.THUMBNAIL,
                            variantName: variant.name,
                            storageKey: variantKey,
                            bucket: config.storageBucket,
                            provider: config.storageProvider.toUpperCase(),
                            mimeType: 'image/webp',
                            sizeBytes: variantBuffer.length,
                            width: variant.width,
                            height: variant.height,
                            status: 'READY',
                        });
                        derivativeTotalBytes += variantBuffer.length;
                    }
                }
                catch (sharpErr) {
                    logger.warn({ fileId, err: sharpErr }, 'Sharp image processing failed or pixel flood detected');
                }
            }
            else if (mimeType === 'image/svg+xml' && fullBuffer) {
                // 3. SVG Sanitization (Strip XXE, scripts, inline event handlers)
                const rawSvg = fullBuffer.toString('utf8');
                const cleanSvg = sanitizeSvgContent(rawSvg);
                if (cleanSvg !== rawSvg) {
                    const cleanBuf = Buffer.from(cleanSvg, 'utf8');
                    await storageService.uploadBuffer(storageKey, cleanBuf, 'image/svg+xml');
                }
            }
            // 4. Update Original Asset dimensions if extracted
            if (originalWidth && originalHeight) {
                const originalAsset = await FileAssetRepository.findByFileAndVariant(fileId, 'original');
                if (originalAsset) {
                    // Update asset dimensions
                    const db = (await import('../../../../../bootstrap/database.bootstrap.js')).getDb();
                    const { fileAssets } = await import('../../../../../db/schema/file.schema.js');
                    const { eq } = await import('drizzle-orm');
                    await db
                        .update(fileAssets)
                        .set({ width: originalWidth, height: originalHeight })
                        .where(eq(fileAssets.id, originalAsset.id));
                }
            }
            // 5. Quota Accounting for Derivatives
            if (derivativeTotalBytes > 0) {
                await FileQuotaService.addUsed(ownerScope, ownerId, derivativeTotalBytes);
            }
            // 6. Transition to READY
            const finalAccountedSize = file.totalAccountedSizeBytes + derivativeTotalBytes;
            await FileRepository.update(fileId, {
                status: FileStatus.READY,
                extension: detectedExtension || extension,
                mimeType: detectedExtension ? getMimeForExtension(detectedExtension) : mimeType,
                totalAccountedSizeBytes: finalAccountedSize,
            });
            await FileCache.invalidate(fileId);
            logger.info({ fileId, derivatives: derivativeTotalBytes }, '✅ File processed successfully');
        }
        catch (err) {
            logger.error({ fileId, err }, '❌ File processing job error');
            await FileRepository.update(fileId, {
                status: FileStatus.FAILED,
                metadata: {
                    ...(file.metadata || {}),
                    processingError: err?.message || 'Processing failed',
                },
            });
            await FileCache.invalidate(fileId);
        }
    }, {
        connection: createQueueRedisConnection(),
        concurrency: 10,
    });
    instrumentWorker(fileProcessWorker);
    return fileProcessWorker;
};
export const stopFileProcessWorker = async () => {
    if (fileProcessWorker) {
        logger.info('👷 Stopping BullMQ File Process Worker...');
        await fileProcessWorker.close();
        fileProcessWorker = null;
    }
};
