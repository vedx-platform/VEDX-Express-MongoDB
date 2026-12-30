import 'package:flutter/material.dart';

enum OrganizationFeature {
  attendance(
    'ATTENDANCE',
    'Student & staff daily & period attendance management',
    Icons.how_to_reg_outlined,
  ),
  homework(
    'HOMEWORK',
    'Class assignments, homework submissions & tracking',
    Icons.assignment_outlined,
  ),
  exams(
    'EXAMS',
    'Exams, gradebooks, report cards & academic evaluations',
    Icons.quiz_outlined,
  ),
  feeCollection(
    'FEE_COLLECTION',
    'Fee structures, online payments, invoicing & receipts',
    Icons.payments_outlined,
  ),
  payroll(
    'PAYROLL',
    'Staff salaries, allowances, deductions & payslip generation',
    Icons.account_balance_wallet_outlined,
  ),
  wallet(
    'WALLET',
    'Digital wallet for campus cafeteria & store purchases',
    Icons.wallet_outlined,
  ),
  library(
    'LIBRARY',
    'Book issue/return catalog management & fines tracking',
    Icons.local_library_outlined,
  ),
  transport(
    'TRANSPORT',
    'School bus routes, vehicle tracking & driver assignment',
    Icons.directions_bus_outlined,
  ),
  hostel(
    'HOSTEL',
    'Dormitory room allocation, warden & visitor logs',
    Icons.hotel_outlined,
  ),
  alumni(
    'ALUMNI',
    'Alumni directory, networking events & graduate tracking',
    Icons.group_outlined,
  );

  final String value;
  final String description;
  final IconData icon;

  const OrganizationFeature(this.value, this.description, this.icon);

  static OrganizationFeature fromString(String val) {
    return OrganizationFeature.values.firstWhere(
      (e) => e.value == val.toUpperCase(),
      orElse: () => OrganizationFeature.attendance,
    );
  }

  String get label => value
      .split('_')
      .map((e) => e[0] + e.substring(1).toLowerCase())
      .join(' ');
}
