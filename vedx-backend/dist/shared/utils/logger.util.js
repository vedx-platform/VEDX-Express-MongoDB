import winston from 'winston';
import config from '../../config/index.js';
const enumerateErrorFormat = winston.format((info) => {
    if (info instanceof Error) {
        Object.assign(info, { message: info.message, stack: info.stack });
    }
    return info;
});
const emojiFormat = winston.format((info) => {
    const emojis = {
        info: 'ℹ️',
        error: '🔴',
        warn: '⚠️',
        debug: '🐛',
        http: '🌐',
        verbose: '📢',
        silly: '🤪',
    };
    info.message = `${emojis[info.level] || ''} ${info.message}`;
    return info;
});
const loggerUtil = winston.createLogger({
    level: config.nodeEnv === 'development' ? 'debug' : 'info',
    format: winston.format.combine(enumerateErrorFormat(), config.nodeEnv === 'development' ? winston.format.colorize() : winston.format.uncolorize(), emojiFormat(), winston.format.splat(), winston.format.printf(({ level, message }) => `${level}: ${message}`)),
    transports: [
        new winston.transports.Console({
            stderrLevels: ['error'],
        }),
    ],
});
export default loggerUtil;
