export class PeriodMapper {
    static toDto(p) {
        return {
            id: p.id,
            organizationId: p.organizationId,
            campusId: p.campusId,
            name: p.name,
            code: p.code,
            startDate: p.startDate,
            endDate: p.endDate,
            isCurrent: p.isCurrent,
            createdAt: p.createdAt.toISOString(),
        };
    }
}
