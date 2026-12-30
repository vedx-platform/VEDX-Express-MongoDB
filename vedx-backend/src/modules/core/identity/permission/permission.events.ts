import { EventEmitter } from 'events';
import { PERMISSION_EVENTS } from './permission.constants.js';

/**
 * Permission event emitter.
 * Listeners are registered in the auth/session service
 * to propagate permission changes to live sessions and WebSocket clients.
 */
export const permissionEmitter = new EventEmitter();

export { PERMISSION_EVENTS };
export default permissionEmitter;
