import jwt from 'jsonwebtoken';
import config from '../../config/index.js';
export const generateToken = (payload, type, expiresIn) => {
    const options = {};
    if (expiresIn !== undefined) {
        options.expiresIn = expiresIn;
    }
    return jwt.sign({ ...payload, type }, config.jwtSecret, options);
};
export const verifyToken = (token) => jwt.verify(token, config.jwtSecret);
