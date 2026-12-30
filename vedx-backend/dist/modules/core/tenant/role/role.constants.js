export var Role;
(function (Role) {
    Role["ORGANIZATION_ADMIN"] = "organization_admin";
    Role["CAMPUS_ADMIN"] = "campus_admin";
    Role["PRINCIPAL"] = "principal";
    Role["TEACHER"] = "teacher";
    Role["DRIVER"] = "driver";
    Role["ACCOUNTANT"] = "accountant";
    Role["LIBRARIAN"] = "librarian";
    Role["STAFF"] = "staff";
    Role["STUDENT"] = "student";
})(Role || (Role = {}));
export const ROLE_CONSTANTS = {
    CACHE_NAMESPACE: 'role',
    CACHE_TTL_SECONDS: 3600,
};
