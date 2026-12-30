import jwt from 'jsonwebtoken';
import config from '../../config/index.js';

export const generateToken = (
  payload: object,
  type: string,
  expiresIn?: jwt.SignOptions['expiresIn'],
): string => {
  const options: jwt.SignOptions = {};
  if (expiresIn !== undefined) {
    options.expiresIn = expiresIn;
  }
  return jwt.sign({ ...payload, type }, config.jwtSecret, options);
};

export const verifyToken = (token: string): jwt.JwtPayload | string =>
  jwt.verify(token, config.jwtSecret);
