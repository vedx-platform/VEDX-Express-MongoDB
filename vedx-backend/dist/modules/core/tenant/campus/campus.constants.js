export { CampusStatus } from './campus.enums.js';
export var CampusFacility;
(function (CampusFacility) {
    CampusFacility["LIBRARY"] = "library";
    CampusFacility["LABORATORY"] = "laboratory";
    CampusFacility["COMPUTER_LAB"] = "computer_lab";
    CampusFacility["SCIENCE_LAB"] = "science_lab";
    CampusFacility["PLAYGROUND"] = "playground";
    CampusFacility["SPORTS_COMPLEX"] = "sports_complex";
    CampusFacility["GYMNASIUM"] = "gymnasium";
    CampusFacility["AUDITORIUM"] = "auditorium";
    CampusFacility["SMART_CLASSROOM"] = "smart_classroom";
    CampusFacility["WIFI"] = "wifi";
    CampusFacility["HOSTEL"] = "hostel";
    CampusFacility["CANTEEN"] = "canteen";
    CampusFacility["MEDICAL_ROOM"] = "medical_room";
    CampusFacility["SECURITY"] = "security";
    CampusFacility["CCTV"] = "cctv";
    CampusFacility["PARKING"] = "parking";
    CampusFacility["GARDEN"] = "garden";
    CampusFacility["SWIMMING_POOL"] = "swimming_pool";
    CampusFacility["CONFERENCE_ROOM"] = "conference_room";
    CampusFacility["STAFF_ROOM"] = "staff_room";
    CampusFacility["POWER_BACKUP"] = "power_backup";
    CampusFacility["DRINKING_WATER"] = "drinking_water";
    CampusFacility["SANITATION"] = "sanitation";
    CampusFacility["DISABLED_FRIENDLY"] = "disabled_friendly";
})(CampusFacility || (CampusFacility = {}));
export var WorkingDay;
(function (WorkingDay) {
    WorkingDay["MONDAY"] = "monday";
    WorkingDay["TUESDAY"] = "tuesday";
    WorkingDay["WEDNESDAY"] = "wednesday";
    WorkingDay["THURSDAY"] = "thursday";
    WorkingDay["FRIDAY"] = "friday";
    WorkingDay["SATURDAY"] = "saturday";
    WorkingDay["SUNDAY"] = "sunday";
})(WorkingDay || (WorkingDay = {}));
export const CAMPUS_CONSTANTS = {
    CACHE_NAMESPACE: 'campus',
    CACHE_TTL_SECONDS: 3600,
};
