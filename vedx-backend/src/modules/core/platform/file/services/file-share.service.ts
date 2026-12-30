import { FileShareRepository } from '../repositories/file-share.repository.js';
import { FileRepository } from '../repositories/file.repository.js';
import { OwnerScope, FILE_ABUSE_LIMITS } from '../file.constants.js';
import { AppError } from '../../../../../shared/errors/app-error.js';
import { STATUS_CODES } from '../../../../../shared/constants/status-codes.js';
import type { AuthContext, FileShareRow } from '../file.types.js';

export interface ShareRecipientInput {
  userId: string;
  permissionLevel: 'VIEW' | 'DOWNLOAD';
}

export class FileShareService {
  static async shareFile(
    fileId: string,
    recipients: ShareRecipientInput[],
    expiresAt?: Date,
    actor?: AuthContext,
  ): Promise<FileShareRow[]> {
    if (!actor?.userId) {
      throw new AppError('Authentication required to share files', STATUS_CODES.UNAUTHORIZED);
    }

    const file = await FileRepository.findById(fileId);
    if (!file) {
      throw new AppError('File not found', STATUS_CODES.NOT_FOUND);
    }

    // Verify actor ownership or admin
    const isOwner =
      (file.ownerScope === OwnerScope.USER && file.ownerUserId === actor.userId) ||
      (file.ownerScope === OwnerScope.ORGANIZATION &&
        file.ownerOrganizationId === actor.organizationId &&
        actor.isAdmin);

    if (!isOwner && !actor.isAdmin) {
      throw new AppError('Only the file owner can grant sharing access', STATUS_CODES.FORBIDDEN);
    }

    // Abuse defense: Validate batch size
    if (recipients.length === 0) {
      throw new AppError('Recipients list cannot be empty', STATUS_CODES.BAD_REQUEST);
    }
    if (recipients.length > FILE_ABUSE_LIMITS.MAX_SHARE_RECIPIENTS_PER_REQUEST) {
      throw new AppError(
        `Exceeded maximum of ${FILE_ABUSE_LIMITS.MAX_SHARE_RECIPIENTS_PER_REQUEST} share recipients per request`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    // Prevent self-sharing
    if (recipients.some((r) => r.userId === actor.userId)) {
      throw new AppError('Cannot share file with yourself', STATUS_CODES.BAD_REQUEST);
    }

    // Abuse defense: Check active share limit on file
    const activeCount = await FileShareRepository.countActiveByFile(fileId);
    if (activeCount + recipients.length > FILE_ABUSE_LIMITS.MAX_ACTIVE_SHARES_PER_FILE) {
      throw new AppError(
        `File share limit reached (max ${FILE_ABUSE_LIMITS.MAX_ACTIVE_SHARES_PER_FILE} active recipients per file)`,
        STATUS_CODES.BAD_REQUEST,
      );
    }

    const shareInserts = recipients.map((r) => ({
      fileId,
      sharedByUserId: actor.userId,
      sharedWithUserId: r.userId,
      permissionLevel: r.permissionLevel || 'VIEW',
      expiresAt: expiresAt || null,
    }));

    return FileShareRepository.createMany(shareInserts);
  }

  static async revokeShare(shareId: string, actor?: AuthContext): Promise<boolean> {
    const revoked = await FileShareRepository.revoke(shareId);
    if (!revoked) {
      throw new AppError('Share grant not found or already revoked', STATUS_CODES.NOT_FOUND);
    }
    return true;
  }

  static async listSharesForFile(fileId: string, actor?: AuthContext): Promise<FileShareRow[]> {
    return FileShareRepository.listActiveByFile(fileId);
  }
}

export default FileShareService;
