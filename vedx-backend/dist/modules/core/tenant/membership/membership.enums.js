export var MembershipStatus;
(function (MembershipStatus) {
    MembershipStatus["INVITED"] = "INVITED";
    MembershipStatus["PENDING"] = "PENDING";
    MembershipStatus["ACTIVE"] = "ACTIVE";
    MembershipStatus["SUSPENDED"] = "SUSPENDED";
    MembershipStatus["REJECTED"] = "REJECTED";
    MembershipStatus["REVOKED"] = "REVOKED";
})(MembershipStatus || (MembershipStatus = {}));
export var MembershipRole;
(function (MembershipRole) {
    MembershipRole["OWNER"] = "OWNER";
    MembershipRole["ADMIN"] = "ADMIN";
    MembershipRole["TEACHER"] = "TEACHER";
    MembershipRole["STUDENT"] = "STUDENT";
    MembershipRole["STAFF"] = "STAFF";
    MembershipRole["PARENT"] = "PARENT";
    MembershipRole["CUSTOM"] = "CUSTOM";
})(MembershipRole || (MembershipRole = {}));
export var EmploymentType;
(function (EmploymentType) {
    EmploymentType["FULL_TIME"] = "FULL_TIME";
    EmploymentType["PART_TIME"] = "PART_TIME";
    EmploymentType["CONTRACT"] = "CONTRACT";
    EmploymentType["INTERN"] = "INTERN";
})(EmploymentType || (EmploymentType = {}));
