import bcrypt from 'bcrypt';
import crypto from 'crypto';
import config from '../../config/index.js';

export const hashData = async (data: string): Promise<string> => {
  return await bcrypt.hash(data, 12);
};

export const compareData = async (data: string, hash: string): Promise<boolean> => {
  return await bcrypt.compare(data, hash);
};

export const hashDeterministic = (data: string): string => {
  return crypto.createHmac('sha256', config.jwtSecret).update(data).digest('hex');
};
