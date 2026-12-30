import { Router } from 'express';
import { FileController } from './file.controller.js';
import { authenticate } from '../../../../shared/middleware/auth.middleware.js';
import { authorize } from '../../identity/permission/index.js';
import { Permission } from '../../identity/permission/permission.constants.js';
import {
  fileUploadLimiter,
  fileDownloadLimiter,
  fileShareLimiter,
} from '../../../../shared/middleware/rate-limiter.middleware.js';
import {
  validateBody,
  validateParams,
  validateQuery,
} from '../../../../shared/middleware/validate.middleware.js';
import {
  fileIdParamSchema,
  sessionIdParamSchema,
  resourceParamsSchema,
  shareIdParamSchema,
  linkIdParamSchema,
  initiateUploadSchema,
  initiateBulkUploadSchema,
  completeBulkUploadSchema,
  linkFileSchema,
  shareFileSchema,
  downloadQuerySchema,
  ownerParamsSchema,
  listFilesSchema,
  deleteBulkSchema,
  uploadPartParamSchema,
  completeUploadBodySchema,
  publicAssetParamsSchema,
} from './file.schema.js';

const router = Router();

// ==========================================
// Public Unauthenticated Assets (CDN/Avatars)
// ==========================================
router.get(
  '/public/:id/:variant?',
  validateParams(publicAssetParamsSchema),
  FileController.getPublicAsset,
);

// All subsequent file routes require authentication
router.use(authenticate);

// ==========================================
// 1. Upload Sessions & Lifecycle
// ==========================================
router.post(
  '/upload-sessions',
  fileUploadLimiter,
  authorize(Permission.FILE_CREATE),
  validateBody(initiateUploadSchema),
  FileController.initiateUpload,
);

router.post(
  '/upload-sessions/bulk',
  fileUploadLimiter,
  authorize(Permission.FILE_CREATE),
  validateBody(initiateBulkUploadSchema),
  FileController.initiateBulkUpload,
);

router.post(
  '/upload-sessions/:sessionId/parts/:partNumber',
  fileUploadLimiter,
  authorize(Permission.FILE_CREATE),
  validateParams(uploadPartParamSchema),
  FileController.getUploadPartUrl,
);

router.post(
  '/upload-sessions/:sessionId/complete',
  fileUploadLimiter,
  authorize(Permission.FILE_CREATE),
  validateParams(sessionIdParamSchema),
  validateBody(completeUploadBodySchema),
  FileController.finalizeUpload,
);

router.post(
  '/upload-sessions/bulk/complete',
  fileUploadLimiter,
  authorize(Permission.FILE_CREATE),
  validateBody(completeBulkUploadSchema),
  FileController.finalizeBulkUpload,
);

router.post(
  '/upload-sessions/:sessionId/abort',
  fileUploadLimiter,
  authorize(Permission.FILE_CREATE),
  validateParams(sessionIdParamSchema),
  FileController.abortUpload,
);

// ==========================================
// 2. Resource Association & Linking
// ==========================================
router.post(
  '/:id/links',
  fileShareLimiter,
  authorize(Permission.FILE_LINK),
  validateParams(fileIdParamSchema),
  validateBody(linkFileSchema),
  FileController.linkFile,
);

router.delete(
  '/:id/links/:linkId',
  authorize(Permission.FILE_LINK),
  validateParams(linkIdParamSchema),
  FileController.unlinkFile,
);

router.get(
  '/resources/:resourceType/:resourceId',
  authorize(Permission.FILE_READ),
  validateParams(resourceParamsSchema),
  FileController.listFilesForResource,
);

// ==========================================
// 3. Named-User Access Sharing
// ==========================================
router.post(
  '/:id/shares',
  fileShareLimiter,
  authorize(Permission.FILE_SHARE),
  validateParams(fileIdParamSchema),
  validateBody(shareFileSchema),
  FileController.shareFile,
);

router.delete(
  '/:id/shares/:shareId',
  authorize(Permission.FILE_SHARE),
  validateParams(shareIdParamSchema),
  FileController.revokeShare,
);

router.get(
  '/:id/shares',
  authorize(Permission.FILE_READ),
  validateParams(fileIdParamSchema),
  FileController.listShares,
);

// ==========================================
// 4. Access, Download & Previews
// ==========================================
router.get(
  '/:id/download',
  fileDownloadLimiter,
  authorize(Permission.FILE_READ),
  validateParams(fileIdParamSchema),
  validateQuery(downloadQuerySchema),
  FileController.getDownloadUrl,
);

router.get(
  '/:id/preview',
  fileDownloadLimiter,
  authorize(Permission.FILE_READ),
  validateParams(fileIdParamSchema),
  validateQuery(downloadQuerySchema),
  FileController.getPreviewUrl,
);

// ==========================================
// 5. File Querying & Lifecycle
// ==========================================
router.get('/stats', authorize(Permission.FILE_READ), FileController.getFileStats);

router.get(
  '/owner/:ownerScope/:ownerId',
  authorize(Permission.FILE_READ),
  validateParams(ownerParamsSchema),
  validateQuery(listFilesSchema),
  FileController.getFilesByOwner,
);

router.get(
  '/:id',
  authorize(Permission.FILE_READ),
  validateParams(fileIdParamSchema),
  FileController.getById,
);

router.delete(
  '/bulk',
  authorize(Permission.FILE_DELETE),
  validateBody(deleteBulkSchema),
  FileController.deleteBulk,
);

router.delete(
  '/:id',
  authorize(Permission.FILE_DELETE),
  validateParams(fileIdParamSchema),
  FileController.delete,
);

export const fileRoutes = router;
