export { CampusStatus } from './campus.enums.js';

export enum CampusFacility {
  LIBRARY = 'library',
  LABORATORY = 'laboratory',
  COMPUTER_LAB = 'computer_lab',
  SCIENCE_LAB = 'science_lab',
  PLAYGROUND = 'playground',
  SPORTS_COMPLEX = 'sports_complex',
  GYMNASIUM = 'gymnasium',
  AUDITORIUM = 'auditorium',
  SMART_CLASSROOM = 'smart_classroom',
  WIFI = 'wifi',
  HOSTEL = 'hostel',
  CANTEEN = 'canteen',
  MEDICAL_ROOM = 'medical_room',
  SECURITY = 'security',
  CCTV = 'cctv',
  PARKING = 'parking',
  GARDEN = 'garden',
  SWIMMING_POOL = 'swimming_pool',
  CONFERENCE_ROOM = 'conference_room',
  STAFF_ROOM = 'staff_room',
  POWER_BACKUP = 'power_backup',
  DRINKING_WATER = 'drinking_water',
  SANITATION = 'sanitation',
  DISABLED_FRIENDLY = 'disabled_friendly',
}

export enum WorkingDay {
  MONDAY = 'monday',
  TUESDAY = 'tuesday',
  WEDNESDAY = 'wednesday',
  THURSDAY = 'thursday',
  FRIDAY = 'friday',
  SATURDAY = 'saturday',
  SUNDAY = 'sunday',
}

export const CAMPUS_CONSTANTS = {
  CACHE_NAMESPACE: 'campus',
  CACHE_TTL_SECONDS: 3600,
} as const;
