import pino from 'pino';
import config from '../../config/index.js';
const sensitiveKeys = [
    'req.headers.authorization',
    'req.headers.cookie',
    'req.headers["set-cookie"]',
    'headers.authorization',
    'headers.cookie',
    'headers["set-cookie"]',
    'password',
    'newPassword',
    'oldPassword',
    'token',
    'accessToken',
    'refreshToken',
    'jwtSecret',
    'otp',
    'secret',
    'secretKey',
    'accessKey',
    'creditCard',
    'pin',
    '*.password',
    '*.token',
    '*.otp',
    '*.secret',
];
const pinoOptions = {
    level: config.logLevel || (config.nodeEnv === 'development' ? 'debug' : 'info'),
    redact: {
        paths: sensitiveKeys,
        censor: '[REDACTED]',
    },
    timestamp: pino.stdTimeFunctions.isoTime,
    serializers: {
        err: pino.stdSerializers.err,
        error: pino.stdSerializers.err,
        req: pino.stdSerializers.req,
        res: pino.stdSerializers.res,
    },
    ...(config.nodeEnv === 'development' && {
        transport: {
            target: 'pino-pretty',
            options: {
                colorize: true,
                translateTime: 'SYS:standard',
                ignore: 'pid,hostname',
            },
        },
    }),
};
export const logger = pino(pinoOptions);
export default logger;
