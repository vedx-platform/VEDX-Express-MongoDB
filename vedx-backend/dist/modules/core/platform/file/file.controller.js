import { FileService } from './file.service.js';
import { FileUploadService } from './services/file-upload.service.js';
import { FileLinkService } from './services/file-link.service.js';
import { FileShareService } from './services/file-share.service.js';
import { FileAccessService } from './services/file-access.service.js';
import { FileMapper } from './file.mapper.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
export class FileController {
    static extractAuth(req) {
        const auth = req.auth || {};
        return {
            userId: auth.userId,
            organizationId: auth.organizationId,
            campusId: auth.campusId,
            role: auth.role,
            isAdmin: auth.role === 'SUPER_ADMIN' || auth.isAdmin,
        };
    }
    // ========== Upload Session Handlers ==========
    static initiateUpload = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const result = await FileUploadService.initiateUpload(auth, req.body);
        successResponse(res, result, 'Upload session initiated successfully', STATUS_CODES.CREATED);
    });
    static initiateBulkUpload = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const results = await FileUploadService.initiateBulkUpload(auth, req.body.items);
        successResponse(res, results, 'Bulk upload sessions initiated successfully', STATUS_CODES.CREATED);
    });
    static getUploadPartUrl = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const sessionId = req.params.sessionId;
        const partNumber = Number(req.params.partNumber);
        const result = await FileUploadService.getUploadPartUrl(sessionId, partNumber, auth);
        successResponse(res, result, 'Upload part URL generated successfully', STATUS_CODES.OK);
    });
    static finalizeUpload = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const sessionId = (req.params.sessionId || req.body.sessionId);
        const parts = req.body?.parts;
        const result = await FileUploadService.finalizeUpload(sessionId, auth, parts);
        successResponse(res, result, 'Upload finalized and queued for processing', STATUS_CODES.OK);
    });
    static finalizeBulkUpload = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const results = await FileUploadService.finalizeBulkUpload(req.body.sessionIds, auth);
        successResponse(res, results, 'Bulk uploads finalized successfully', STATUS_CODES.OK);
    });
    static abortUpload = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const sessionId = req.params.sessionId;
        await FileUploadService.abortSession(sessionId, auth);
        successResponse(res, null, 'Upload session aborted', STATUS_CODES.OK);
    });
    static getPublicAsset = asyncHandlerUtil(async (req, res) => {
        const fileId = req.params.id;
        const variant = req.params.variant;
        const result = await FileAccessService.getPublicAsset(fileId, variant);
        if (req.query.redirect === 'false' || req.headers.accept?.includes('application/json')) {
            successResponse(res, result, 'Public asset retrieved successfully', STATUS_CODES.OK);
            return;
        }
        res.redirect(result.url);
    });
    // ========== Resource Association Handlers ==========
    static linkFile = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const link = await FileLinkService.linkFile(req.params.id, req.body.resourceType, req.body.resourceId, req.body.purpose, req.body.sortOrder, auth);
        successResponse(res, link, 'File linked to resource successfully', STATUS_CODES.CREATED);
    });
    static unlinkFile = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        await FileLinkService.unlinkFile(req.params.linkId, auth);
        successResponse(res, null, 'File unlinked from resource successfully', STATUS_CODES.OK);
    });
    static listFilesForResource = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const files = await FileLinkService.listFilesForResource(req.params.resourceType, req.params.resourceId, auth);
        successResponse(res, files, 'Resource files retrieved successfully', STATUS_CODES.OK);
    });
    // ========== Named-User Sharing Handlers ==========
    static shareFile = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const shares = await FileShareService.shareFile(req.params.id, req.body.recipients, req.body.expiresAt ? new Date(req.body.expiresAt) : undefined, auth);
        successResponse(res, { sharedCount: shares.length }, 'File shared successfully', STATUS_CODES.CREATED);
    });
    static revokeShare = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        await FileShareService.revokeShare(req.params.shareId, auth);
        successResponse(res, null, 'Share grant revoked successfully', STATUS_CODES.OK);
    });
    static listShares = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const shares = await FileShareService.listSharesForFile(req.params.id, auth);
        successResponse(res, shares, 'File shares retrieved successfully', STATUS_CODES.OK);
    });
    // ========== Access & Download Handlers ==========
    static getDownloadUrl = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const variant = req.query.variant || 'original';
        const result = await FileAccessService.getDownloadUrl(req.params.id, variant, auth);
        successResponse(res, result, 'Download URL generated successfully', STATUS_CODES.OK);
    });
    static getPreviewUrl = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const variant = req.query.variant || 'thumb_300';
        const result = await FileAccessService.getPreviewUrl(req.params.id, variant, auth);
        successResponse(res, result, 'Preview URL generated successfully', STATUS_CODES.OK);
    });
    // ========== File Lifecycle & Management Handlers ==========
    static getById = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const file = await FileService.getById(req.params.id, auth);
        successResponse(res, FileMapper.toDto(file), 'File retrieved successfully', STATUS_CODES.OK);
    });
    static delete = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        await FileService.delete(req.params.id, auth.userId);
        successResponse(res, null, 'File deleted successfully', STATUS_CODES.OK);
    });
    static deleteBulk = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const result = await FileService.deleteBulkFiles(req.body.fileIds, auth.userId);
        successResponse(res, result, 'Files deleted successfully', STATUS_CODES.OK);
    });
    static getFilesByOwner = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const query = req.query;
        const result = await FileService.getFilesByOwner(req.params.ownerScope, req.params.ownerId, query, auth);
        successResponse(res, {
            data: result.data.map(FileMapper.toDto),
            nextCursor: result.nextCursor,
        }, 'Files retrieved successfully', STATUS_CODES.OK);
    });
    static getFileStats = asyncHandlerUtil(async (req, res) => {
        const auth = FileController.extractAuth(req);
        const stats = await FileService.getFileStats(auth.userId);
        successResponse(res, stats, 'File statistics retrieved successfully', STATUS_CODES.OK);
    });
}
export default FileController;
