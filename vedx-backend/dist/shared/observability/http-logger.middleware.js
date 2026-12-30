import { pinoHttp } from 'pino-http';
import { v4 as uuidv4 } from 'uuid';
import logger from './logger.js';
export const httpLogger = pinoHttp({
    logger,
    genReqId: (req, res) => {
        const existingId = req.headers['x-request-id'];
        const requestId = existingId || uuidv4();
        res.setHeader('X-Request-Id', requestId);
        return requestId;
    },
    customLogLevel: (_req, res, err) => {
        if (res.statusCode >= 500 || err)
            return 'error';
        if (res.statusCode >= 400)
            return 'warn';
        return 'info';
    },
    customSuccessMessage: (req, res) => {
        return `${req.method} ${req.url} -> ${res.statusCode}`;
    },
    customErrorMessage: (req, res, err) => {
        return `${req.method} ${req.url} -> ${res.statusCode} | Error: ${err.message}`;
    },
    customProps: (req) => {
        const auth = req.auth;
        return {
            ...(auth?.userId && { userId: auth.userId }),
            ...(auth?.organizationId && { organizationId: auth.organizationId }),
        };
    },
    autoLogging: {
        ignore: (req) => {
            const url = req.url || '';
            return url.startsWith('/health') || url === '/metrics';
        },
    },
});
export default httpLogger;
