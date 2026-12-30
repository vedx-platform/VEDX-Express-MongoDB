import { Request, Response } from 'express';
import { healthService } from './health.service.js';
import { STATUS_CODES } from '../constants/status-codes.js';

export class HealthController {
  live = (_req: Request, res: Response): void => {
    const report = healthService.getLiveness();
    res.status(STATUS_CODES.OK).json(report);
  };

  ready = async (_req: Request, res: Response): Promise<void> => {
    const report = await healthService.getReadiness();
    const statusCode =
      report.status === 'healthy' ? STATUS_CODES.OK : STATUS_CODES.SERVICE_UNAVAILABLE;
    res.status(statusCode).json(report);
  };
}

export const healthController = new HealthController();
