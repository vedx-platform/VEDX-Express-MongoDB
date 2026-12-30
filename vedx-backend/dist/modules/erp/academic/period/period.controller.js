import { PeriodService } from './period.service.js';
import { asyncHandlerUtil } from '../../../../shared/utils/async-handler.util.js';
import { successResponse } from '../../../../shared/utils/response.util.js';
import { STATUS_CODES } from '../../../../shared/constants/status-codes.js';
export class PeriodController {
    static list = asyncHandlerUtil(async (req, res) => {
        const query = req.query;
        const organizationId = query.organizationId || req.auth?.organizationId;
        const result = await PeriodService.list({ ...query, organizationId });
        successResponse(res, result, 'Academic periods retrieved successfully', STATUS_CODES.OK);
    });
    static getById = asyncHandlerUtil(async (req, res) => {
        const p = await PeriodService.getById(req.params.id);
        successResponse(res, p, 'Academic period retrieved successfully', STATUS_CODES.OK);
    });
    static getByOrganizationId = asyncHandlerUtil(async (req, res) => {
        const organizationId = (req.params.organizationId || req.query.organizationId);
        const list = await PeriodService.getByOrganizationId(organizationId);
        successResponse(res, list, 'Academic periods retrieved successfully', STATUS_CODES.OK);
    });
    static create = asyncHandlerUtil(async (req, res) => {
        const result = await PeriodService.create({
            ...req.body,
            createdBy: req.auth?.userId,
        });
        successResponse(res, result, 'Academic period created successfully', STATUS_CODES.CREATED);
    });
    static update = asyncHandlerUtil(async (req, res) => {
        const updated = await PeriodService.update(req.params.id, {
            ...req.body,
            updatedBy: req.auth?.userId,
        });
        successResponse(res, updated, 'Academic period updated successfully', STATUS_CODES.OK);
    });
    static delete = asyncHandlerUtil(async (req, res) => {
        await PeriodService.delete(req.params.id, req.auth?.userId);
        successResponse(res, null, 'Academic period deleted successfully', STATUS_CODES.OK);
    });
}
