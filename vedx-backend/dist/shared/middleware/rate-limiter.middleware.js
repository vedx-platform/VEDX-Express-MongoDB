import rateLimit from 'express-rate-limit';
import RedisStore from 'rate-limit-redis';
import { redis } from '../../bootstrap/redis.bootstrap.js';
export const globalLimiter = rateLimit({
    windowMs: 60 * 60 * 1000, // 1 hour
    max: 1000,
    standardHeaders: true,
    legacyHeaders: false,
    skip: () => process.env.NODE_ENV === 'development',
    store: new RedisStore({
        sendCommand: (...args) => redis.call(...args),
    }),
});
export const authLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 5,
    skipSuccessfulRequests: true,
    standardHeaders: true,
    legacyHeaders: false,
    skip: () => process.env.NODE_ENV === 'development',
    store: new RedisStore({
        sendCommand: (...args) => redis.call(...args),
    }),
});
export const otpVerificationLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 10,
    standardHeaders: true,
    legacyHeaders: false,
    validate: false,
    skip: () => process.env.NODE_ENV === 'development',
    store: new RedisStore({
        sendCommand: (...args) => redis.call(...args),
    }),
    keyGenerator: (req) => {
        if (req.auth?.userId) {
            return `user:${req.auth.userId}:otp-verify`;
        }
        return `ip:${req.ip || 'unknown'}:otp-verify`;
    },
});
export const fileUploadLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 minutes
    max: 30, // 30 upload sessions per 15 min
    standardHeaders: true,
    legacyHeaders: false,
    skip: () => process.env.NODE_ENV === 'development',
    store: new RedisStore({
        sendCommand: (...args) => redis.call(...args),
    }),
    keyGenerator: (req) => {
        if (req.auth?.userId) {
            return `user:${req.auth.userId}:file-upload`;
        }
        return `ip:${req.ip || 'unknown'}:file-upload`;
    },
});
export const fileDownloadLimiter = rateLimit({
    windowMs: 60 * 1000, // 1 minute
    max: 120, // 120 download URLs per minute
    standardHeaders: true,
    legacyHeaders: false,
    skip: () => process.env.NODE_ENV === 'development',
    store: new RedisStore({
        sendCommand: (...args) => redis.call(...args),
    }),
    keyGenerator: (req) => {
        if (req.auth?.userId) {
            return `user:${req.auth.userId}:file-download`;
        }
        return `ip:${req.ip || 'unknown'}:file-download`;
    },
});
export const fileShareLimiter = rateLimit({
    windowMs: 60 * 1000, // 1 minute
    max: 20, // 20 share/link calls per minute
    standardHeaders: true,
    legacyHeaders: false,
    skip: () => process.env.NODE_ENV === 'development',
    store: new RedisStore({
        sendCommand: (...args) => redis.call(...args),
    }),
    keyGenerator: (req) => {
        if (req.auth?.userId) {
            return `user:${req.auth.userId}:file-share`;
        }
        return `ip:${req.ip || 'unknown'}:file-share`;
    },
});
