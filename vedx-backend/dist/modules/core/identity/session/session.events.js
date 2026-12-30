import { logger } from '../../../../shared/observability/index.js';
import { SessionService } from './session.service.js';
export const registerSessionEventListeners = () => {
    // 1. Identity / User Lifecycle Listeners
    try {
        import('../user/index.js')
            .then(({ identityEventEmitter, IDENTITY_EVENTS }) => {
            identityEventEmitter.on(IDENTITY_EVENTS.USER_PERMISSIONS_CHANGED, async ({ userId, permissions }) => {
                try {
                    logger.info(`[SessionEvents] USER_PERMISSIONS_CHANGED received for user: ${userId}`);
                    await SessionService.updateUserSessionPermissions(userId, permissions);
                }
                catch (err) {
                    logger.error(`[SessionEvents] USER_PERMISSIONS_CHANGED error: ${err.message}`);
                }
            });
            identityEventEmitter.on(IDENTITY_EVENTS.USER_STATUS_CHANGED, async ({ userId, status }) => {
                try {
                    logger.info(`[SessionEvents] USER_STATUS_CHANGED received for user: ${userId}, status: ${status}`);
                    const statusUpper = String(status).toUpperCase();
                    if (statusUpper === 'DELETED') {
                        await SessionService.updateUserSessionStatuses(userId, null, 'USER_DELETED');
                    }
                    else if (statusUpper === 'BLOCKED') {
                        await SessionService.updateUserSessionStatuses(userId, null, 'USER_BLOCKED');
                    }
                    else if (statusUpper === 'SUSPENDED') {
                        await SessionService.updateUserSessionStatuses(userId, null, 'USER_SUSPENDED');
                    }
                }
                catch (err) {
                    logger.error(`[SessionEvents] USER_STATUS_CHANGED error: ${err.message}`);
                }
            });
            identityEventEmitter.on(IDENTITY_EVENTS.USER_PHONE_CHANGED, async ({ userId, currentTokenHash }) => {
                try {
                    logger.info(`[SessionEvents] USER_PHONE_CHANGED received for user: ${userId}`);
                    if (currentTokenHash) {
                        await SessionService.revokeAllOtherUserSessions(userId, currentTokenHash);
                    }
                    else {
                        await SessionService.logoutAllUserSessions(userId);
                    }
                }
                catch (err) {
                    logger.error(`[SessionEvents] USER_PHONE_CHANGED error: ${err.message}`);
                }
            });
            logger.info('[SessionEvents] Registered identity event listeners for Session module');
        })
            .catch((err) => {
            logger.warn(`[SessionEvents] Could not load identityEventEmitter: ${err.message}`);
        });
    }
    catch (err) {
        logger.warn(`[SessionEvents] Failed to initialize identity listeners: ${err.message}`);
    }
    // 2. Permission Event Listeners
    try {
        import('../permission/index.js')
            .then(({ permissionEmitter, PERMISSION_EVENTS }) => {
            if (!permissionEmitter)
                return;
            permissionEmitter.on(PERMISSION_EVENTS.GLOBAL_CHANGED, ({ userId }) => {
                SessionService.pushGlobalPermUpdate(userId).catch((err) => {
                    logger.error(`[SessionEvents] Failed pushing global perm update: ${err.message}`);
                });
            });
            permissionEmitter.on(PERMISSION_EVENTS.MEMBERSHIP_CHANGED, ({ membershipId, computed }) => {
                SessionService.pushMembershipPermUpdate(membershipId, computed).catch((err) => {
                    logger.error(`[SessionEvents] Failed pushing membership perm update: ${err.message}`);
                });
            });
            permissionEmitter.on(PERMISSION_EVENTS.ORGANIZATION_GRANT_CHANGED, ({ userId, organizationId }) => {
                SessionService.pushOrganizationGrantUpdate(userId, organizationId).catch((err) => {
                    logger.error(`[SessionEvents] Failed pushing organization grant update: ${err.message}`);
                });
            });
            logger.info('[SessionEvents] Registered permission listeners for Session module');
        })
            .catch((err) => {
            logger.warn(`[SessionEvents] Could not load permissionEmitter: ${err.message}`);
        });
    }
    catch (err) {
        logger.warn(`[SessionEvents] Failed to initialize permission listeners: ${err.message}`);
    }
};
// Register listeners on module load
registerSessionEventListeners();
