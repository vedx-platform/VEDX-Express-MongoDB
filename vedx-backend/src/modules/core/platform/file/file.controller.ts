import type { Request, Response } from 'express';
import { FileService } from './file.service.js';
import { FileUploadService } from './services/file-upload.service.js';
import { FileLinkService } from './services/file-link.service.js';
import { FileShareService } from './services/file-share.service.js';
import { FileAccessService } from './services/file-access.service.js';
import { FileMapper } from './file.mapper.js';
import { OwnerScope } from './file.constants.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
import type { AuthContext } from './file.types.js';

export class FileController {
  private static extractAuth(req: Request): AuthContext {
    const auth = (req as any).auth || {};
    return {
      userId: auth.userId as string,
      organizationId: auth.organizationId as string | undefined,
      campusId: auth.campusId as string | undefined,
      role: auth.role as string | undefined,
      isAdmin: auth.role === 'SUPER_ADMIN' || auth.isAdmin,
    };
  }

  // ========== Upload Session Handlers ==========
  static initiateUpload = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const result = await FileUploadService.initiateUpload(auth, req.body);
    successResponse(res, result, 'Upload session initiated successfully', STATUS_CODES.CREATED);
  });

  static initiateBulkUpload = asyncHandlerUtil(
    async (req: Request, res: Response): Promise<void> => {
      const auth = FileController.extractAuth(req);
      const results = await FileUploadService.initiateBulkUpload(auth, req.body.items);
      successResponse(
        res,
        results,
        'Bulk upload sessions initiated successfully',
        STATUS_CODES.CREATED,
      );
    },
  );

  static getUploadPartUrl = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const sessionId = req.params.sessionId as string;
    const partNumber = Number(req.params.partNumber);
    const result = await FileUploadService.getUploadPartUrl(sessionId, partNumber, auth);
    successResponse(res, result, 'Upload part URL generated successfully', STATUS_CODES.OK);
  });

  static finalizeUpload = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const sessionId = (req.params.sessionId || req.body.sessionId) as string;
    const parts = req.body?.parts;
    const result = await FileUploadService.finalizeUpload(sessionId, auth, parts);
    successResponse(res, result, 'Upload finalized and queued for processing', STATUS_CODES.OK);
  });

  static finalizeBulkUpload = asyncHandlerUtil(
    async (req: Request, res: Response): Promise<void> => {
      const auth = FileController.extractAuth(req);
      const results = await FileUploadService.finalizeBulkUpload(req.body.sessionIds, auth);
      successResponse(res, results, 'Bulk uploads finalized successfully', STATUS_CODES.OK);
    },
  );

  static abortUpload = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const sessionId = req.params.sessionId as string;
    await FileUploadService.abortSession(sessionId, auth);
    successResponse(res, null, 'Upload session aborted', STATUS_CODES.OK);
  });

  static getPublicAsset = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const fileId = req.params.id as string;
    const variant = req.params.variant as string | undefined;
    const result = await FileAccessService.getPublicAsset(fileId, variant);
    if (req.query.redirect === 'false' || req.headers.accept?.includes('application/json')) {
      successResponse(res, result, 'Public asset retrieved successfully', STATUS_CODES.OK);
      return;
    }
    res.redirect(result.url);
  });

  // ========== Resource Association Handlers ==========
  static linkFile = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const link = await FileLinkService.linkFile(
      req.params.id as string,
      req.body.resourceType,
      req.body.resourceId,
      req.body.purpose,
      req.body.sortOrder,
      auth,
    );
    successResponse(res, link, 'File linked to resource successfully', STATUS_CODES.CREATED);
  });

  static unlinkFile = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    await FileLinkService.unlinkFile(req.params.linkId as string, auth);
    successResponse(res, null, 'File unlinked from resource successfully', STATUS_CODES.OK);
  });

  static listFilesForResource = asyncHandlerUtil(
    async (req: Request, res: Response): Promise<void> => {
      const auth = FileController.extractAuth(req);
      const files = await FileLinkService.listFilesForResource(
        req.params.resourceType as string,
        req.params.resourceId as string,
        auth,
      );
      successResponse(res, files, 'Resource files retrieved successfully', STATUS_CODES.OK);
    },
  );

  // ========== Named-User Sharing Handlers ==========
  static shareFile = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const shares = await FileShareService.shareFile(
      req.params.id as string,
      req.body.recipients,
      req.body.expiresAt ? new Date(req.body.expiresAt) : undefined,
      auth,
    );
    successResponse(
      res,
      { sharedCount: shares.length },
      'File shared successfully',
      STATUS_CODES.CREATED,
    );
  });

  static revokeShare = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    await FileShareService.revokeShare(req.params.shareId as string, auth);
    successResponse(res, null, 'Share grant revoked successfully', STATUS_CODES.OK);
  });

  static listShares = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const shares = await FileShareService.listSharesForFile(req.params.id as string, auth);
    successResponse(res, shares, 'File shares retrieved successfully', STATUS_CODES.OK);
  });

  // ========== Access & Download Handlers ==========
  static getDownloadUrl = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const variant = (req.query.variant as string) || 'original';
    const result = await FileAccessService.getDownloadUrl(req.params.id as string, variant, auth);
    successResponse(res, result, 'Download URL generated successfully', STATUS_CODES.OK);
  });

  static getPreviewUrl = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const variant = (req.query.variant as string) || 'thumb_300';
    const result = await FileAccessService.getPreviewUrl(req.params.id as string, variant, auth);
    successResponse(res, result, 'Preview URL generated successfully', STATUS_CODES.OK);
  });

  // ========== File Lifecycle & Management Handlers ==========
  static getById = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const file = await FileService.getById(req.params.id as string, auth);
    successResponse(res, FileMapper.toDto(file), 'File retrieved successfully', STATUS_CODES.OK);
  });

  static delete = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    await FileService.delete(req.params.id as string, auth.userId);
    successResponse(res, null, 'File deleted successfully', STATUS_CODES.OK);
  });

  static deleteBulk = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const result = await FileService.deleteBulkFiles(req.body.fileIds, auth.userId);
    successResponse(res, result, 'Files deleted successfully', STATUS_CODES.OK);
  });

  static getFilesByOwner = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const query = req.query as any;
    const result = await FileService.getFilesByOwner(
      req.params.ownerScope as OwnerScope,
      req.params.ownerId as string,
      query,
      auth,
    );
    successResponse(
      res,
      {
        data: result.data.map(FileMapper.toDto),
        nextCursor: result.nextCursor,
      },
      'Files retrieved successfully',
      STATUS_CODES.OK,
    );
  });

  static getFileStats = asyncHandlerUtil(async (req: Request, res: Response): Promise<void> => {
    const auth = FileController.extractAuth(req);
    const stats = await FileService.getFileStats(auth.userId);
    successResponse(res, stats, 'File statistics retrieved successfully', STATUS_CODES.OK);
  });
}

export default FileController;
