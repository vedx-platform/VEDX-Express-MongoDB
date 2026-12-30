import { EventEmitter } from 'events';
class IdentityEventEmitter extends EventEmitter {
}
export const identityEventEmitter = new IdentityEventEmitter();
export const IDENTITY_EVENTS = {
    USER_PERMISSIONS_CHANGED: 'USER_PERMISSIONS_CHANGED',
    USER_STATUS_CHANGED: 'USER_STATUS_CHANGED',
    USER_PHONE_CHANGED: 'USER_PHONE_CHANGED',
};
