export var SessionStatus;
(function (SessionStatus) {
    SessionStatus["ACTIVE"] = "ACTIVE";
    SessionStatus["EXPIRED"] = "EXPIRED";
    SessionStatus["REVOKED"] = "REVOKED";
    SessionStatus["USER_BLOCKED"] = "USER_BLOCKED";
    SessionStatus["USER_SUSPENDED"] = "USER_SUSPENDED";
    SessionStatus["USER_DELETED"] = "USER_DELETED";
    SessionStatus["ORG_BLOCKED"] = "ORG_BLOCKED";
    SessionStatus["ORG_SUSPENDED"] = "ORG_SUSPENDED";
    SessionStatus["CAMPUS_BLOCKED"] = "CAMPUS_BLOCKED";
    SessionStatus["CAMPUS_SUSPENDED"] = "CAMPUS_SUSPENDED";
    SessionStatus["MEMBERSHIP_BLOCKED"] = "MEMBERSHIP_BLOCKED";
    SessionStatus["MEMBERSHIP_SUSPENDED"] = "MEMBERSHIP_SUSPENDED";
    SessionStatus["MEMBERSHIP_REVOKED"] = "MEMBERSHIP_REVOKED";
})(SessionStatus || (SessionStatus = {}));
