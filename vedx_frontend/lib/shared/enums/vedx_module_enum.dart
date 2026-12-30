import 'package:flutter/material.dart';

enum VedxModule {
  // --- Global Identity & Auth Registry ---
  auth(
    label: 'Authentication',
    description: 'Manages OTP log-in, user sessions, and credentials.',
    icon: Icons.vpn_key,
  ),
  user(
    label: 'User',
    description:
        'Manages global user profiles, accounts, and identification metadata.',
    icon: Icons.person,
  ),
  organization(
    label: 'Organization',
    description:
        'Manages the global register of all institutions on the platform.',
    icon: Icons.business,
  ),
  campus(
    label: 'Campus',
    description: 'Manages branches, physical units, and campus settings.',
    icon: Icons.domain,
  ),
  role(
    label: 'Role',
    description: 'Manages roles, bitmasks, and permission layouts.',
    icon: Icons.admin_panel_settings,
  ),
  membership(
    label: 'Membership',
    description: 'Manages user-to-organization affiliations and access scopes.',
    icon: Icons.people_alt,
  ),

  // --- Global Social & Interaction ---
  chat(
    label: 'Chat Messaging',
    description: 'Manages cross-org and peer-to-peer real-time communication.',
    icon: Icons.chat,
  ),
  story(
    label: 'Stories',
    description:
        'Manages status updates visible to followers across organizations.',
    icon: Icons.history,
  ),
  post(
    label: 'Feeds & Posts',
    description: 'Manages central social feeds, likes, and comments.',
    icon: Icons.feed,
  ),
  follow(
    label: 'Social Relationships',
    description: 'Tracks followings and connections between users.',
    icon: Icons.person_add,
  ),

  // --- Global Gamification & Rewards ---
  points(
    label: 'Points Engine',
    description: 'Manages XP points calculations and balances.',
    icon: Icons.monetization_on,
  ),
  badges(
    label: 'Milestones & Badges',
    description: 'Manages achievement levels and profile badges.',
    icon: Icons.military_tech,
  ),
  leaderboard(
    label: 'Leaderboard Rankings',
    description: 'Manages global user performance and XP rankings.',
    icon: Icons.leaderboard,
  ),
  streak(
    label: 'Streaks',
    description: 'Tracks user consistency and daily usage metrics.',
    icon: Icons.bolt,
  ),

  // --- Global Monetization & Earning ---
  marketplace(
    label: 'Marketplace',
    description: 'Manages catalog stores for courses and digital assets.',
    icon: Icons.store,
  ),
  ads(
    label: 'Ad Network',
    description: 'Manages ad setups, targeting, and revenue statistics.',
    icon: Icons.ad_units,
  ),
  premium(
    label: 'Premium Plans',
    description:
        'Manages global subscription and licensing tier configurations.',
    icon: Icons.card_membership,
  ),

  // --- Global FinTech ---
  fintech(
    label: 'Fintech Payments',
    description: 'Manages payment gateway configurations and processing rules.',
    icon: Icons.payment,
  ),

  // --- Global Career & Placement ---
  jobPortal(
    label: 'Job Portal',
    description: 'Manages campus postings, vacancies, and applications.',
    icon: Icons.work,
  ),
  internship(
    label: 'Internship Tracker',
    description: 'Tracks student internship programs and evaluations.',
    icon: Icons.assignment_ind,
  ),
  skillGap(
    label: 'Skill Gap Analysis',
    description: 'Manages AI evaluations of skills vs market requirements.',
    icon: Icons.psychology,
  ),

  // --- Org Access & Billing ---

  billing(
    label: 'SaaS Billing',
    description:
        'Manages institution-level SaaS invoices, payments, and receipts.',
    icon: Icons.receipt_long,
  ),
  subscription(
    label: 'Entitlements',
    description: 'Tracks features unlocked for the specific organization.',
    icon: Icons.star,
  ),
  featureFlags(
    label: 'Feature Flags',
    description: 'Controls toggling of feature availability per organization.',
    icon: Icons.toggle_on,
  ),

  // --- Academic Foundation ---
  academicYear(
    label: 'Academic Cycles',
    description: 'Manages year settings, semesters, and sessions.',
    icon: Icons.calendar_today,
  ),
  academicUnit(
    label: 'Departments & Programs',
    description: 'Manages departments, curricula pathways, and classrooms.',
    icon: Icons.layers,
  ),
  subject(
    label: 'Subject Directory',
    description: 'Manages subject metadata, books, and teacher allocations.',
    icon: Icons.book,
  ),
  syllabus(
    label: 'Syllabus',
    description: 'Manages curriculum chapters and milestone expectations.',
    icon: Icons.menu_book,
  ),

  // --- Daily Academic Operations ---
  homework(
    label: 'Homework Tasks',
    description: 'Manages daily home assignments and evaluations.',
    icon: Icons.edit_note,
  ),
  assignment(
    label: 'Academic Submissions',
    description: 'Manages graded student assignments.',
    icon: Icons.task,
  ),
  lessonPlan(
    label: 'Lesson Planner',
    description: 'Tracks lesson status, materials, and learning objectives.',
    icon: Icons.next_plan,
  ),
  studyMaterial(
    label: 'Study Materials',
    description: 'Manages class files, documents, and video distribution.',
    icon: Icons.folder_open,
  ),
  timetable(
    label: 'Resource Schedules',
    description: 'Manages staff schedules and room resources.',
    icon: Icons.schedule,
  ),
  routine(
    label: 'Daily Routines',
    description: 'Tracks batch execution and class execution logs.',
    icon: Icons.view_timeline,
  ),

  // --- Exams & Assessment ---
  exam(
    label: 'Formal Exams',
    description: 'Manages term assessments and grades.',
    icon: Icons.quiz,
  ),
  examSchedule(
    label: 'Exam Timetables',
    description: 'Manages test locations, seating plans, and invigilation.',
    icon: Icons.date_range,
  ),
  questionBank(
    label: 'Question Bank',
    description: 'Manages global and org-wide question lists.',
    icon: Icons.storage,
  ),
  quiz(
    label: 'Light Quizzes',
    description: 'Manages quick checks and pop quizzes.',
    icon: Icons.rate_review,
  ),
  result(
    label: 'Result Reports',
    description: 'Tracks grading details and marks cards.',
    icon: Icons.grade,
  ),
  promotion(
    label: 'Batch Promotions',
    description: 'Manages transition conditions for academic upgrades.',
    icon: Icons.upgrade,
  ),

  // --- Attendance & Discipline ---
  attendance(
    label: 'Daily Presence',
    description: 'Tracks student and staff daily attendance logs.',
    icon: Icons.co_present,
  ),
  lateExit(
    label: 'Time Discipline',
    description: 'Tracks late entry and early exit occurrences.',
    icon: Icons.door_sliding,
  ),
  discipline(
    label: 'Behavioral Incidents',
    description: 'Logs rules infractions and suspension orders.',
    icon: Icons.gavel,
  ),
  leave(
    label: 'Time Off Request',
    description: 'Manages leave workflows for students and staff.',
    icon: Icons.time_to_leave,
  ),

  // --- Communication & Engagement ---
  announcement(
    label: 'Announcements',
    description: 'Manages general notice board updates.',
    icon: Icons.campaign,
  ),
  circular(
    label: 'Circulars',
    description: 'Manages compliance orders and formal notices.',
    icon: Icons.assignment_turned_in,
  ),
  pushNotif(
    label: 'Push Alerts',
    description: 'Sends real-time messages to mobile devices.',
    icon: Icons.notifications_active,
  ),
  polling(
    label: 'Opinion Polling',
    description: 'Manages interactive votes.',
    icon: Icons.poll,
  ),
  survey(
    label: 'Surveys',
    description: 'Manages feedback forms.',
    icon: Icons.feedback,
  ),
  appreciation(
    label: 'Appreciations',
    description: 'Manages recognitions and rewards listings.',
    icon: Icons.star_border,
  ),
  wish(
    label: 'Celebrations',
    description: 'Manages events and birthdays wishing configurations.',
    icon: Icons.cake,
  ),
  feedback(
    label: 'Feedback Loops',
    description: 'Tracks Parent-Teacher messages.',
    icon: Icons.rate_review_outlined,
  ),

  // --- Tasks, Workflow & Enquiry ---
  todo(
    label: 'Staff Tasks',
    description: 'Manages internal action items.',
    icon: Icons.checklist,
  ),
  enquiry(
    label: 'Admissions Leads',
    description: 'Manages new registration leads.',
    icon: Icons.contacts,
  ),
  followUp(
    label: 'Lead Follow-ups',
    description: 'Tracks CRM notes and follow-up activities.',
    icon: Icons.connect_without_contact,
  ),

  // --- Document & Template System ---
  docTemplate(
    label: 'Visual Templates',
    description: 'Manages PDF layouts for reports.',
    icon: Icons.picture_as_pdf,
  ),
  docGenerator(
    label: 'Certificate Engine',
    description: 'Manages bonafides, transcripts, and bulk generation.',
    icon: Icons.print,
  ),
  certificates(
    label: 'Credentials',
    description: 'Manages course completion credentials.',
    icon: Icons.card_membership_outlined,
  ),
  idCard(
    label: 'ID Badges',
    description: 'Manages printable and smart card layouts.',
    icon: Icons.badge,
  ),
  entryPass(
    label: 'Entry Passes',
    description: 'Manages visitor and exam ticket validations.',
    icon: Icons.confirmation_number,
  ),
  issueLog(
    label: 'Document Audit Logs',
    description: 'Logs printed and shared document logs.',
    icon: Icons.view_list,
  ),

  // --- Infrastructure ---
  infrastructure(
    label: 'Real Estate Layouts',
    description: 'Manages buildings, blocks, and properties.',
    icon: Icons.location_city,
  ),
  room(
    label: 'Class Allocations',
    description: 'Manages lecture halls and lab allocation details.',
    icon: Icons.meeting_room,
  ),
  asset(
    label: 'Inventory Trackers',
    description: 'Manages furniture, fixtures, and technology items.',
    icon: Icons.devices,
  ),
  hostel(
    label: 'Hostel Rooms',
    description: 'Manages room bookings and boarder profiles.',
    icon: Icons.hotel,
  ),
  transport(
    label: 'Fleet & Routes',
    description: 'Manages school buses, drivers, and route tracking.',
    icon: Icons.directions_bus,
  ),
  library(
    label: 'Library Catalogs',
    description: 'Manages books catalog, checkouts, and returns.',
    icon: Icons.local_library,
  ),

  // --- Events ---
  event(
    label: 'Calendar Events',
    description: 'Manages calendars and sports events.',
    icon: Icons.event_available,
  ),
  gallery(
    label: 'Media Galleries',
    description: 'Manages highlight photos and clips.',
    icon: Icons.photo_library,
  ),
  mediaLibrary(
    label: 'File Collections',
    description: 'Manages media files storage.',
    icon: Icons.perm_media,
  ),

  // --- Finance & HR ---
  feeCategory(
    label: 'Fee Categories',
    description: 'Manages structural categories for fee receipts.',
    icon: Icons.category,
  ),
  feeStructure(
    label: 'Fee Structures',
    description: 'Manages overall cost policies.',
    icon: Icons.payments,
  ),
  feeCollection(
    label: 'Collected Fees',
    description: 'Tracks received payments and balances.',
    icon: Icons.receipt,
  ),
  wallet(
    label: 'Internal Wallet',
    description: 'Manages balance transfers and transactions.',
    icon: Icons.account_balance_wallet,
  ),
  payroll(
    label: 'Payroll Setups',
    description: 'Manages salary templates.',
    icon: Icons.monetization_on_outlined,
  ),
  salary(
    label: 'Salary Payouts',
    description: 'Logs employee payout receipts.',
    icon: Icons.money,
  ),
  expense(
    label: 'Operations Expenses',
    description: 'Logs operating payments.',
    icon: Icons.price_change,
  ),

  // --- Wellness & Safeguarding ---
  counseling(
    label: 'Counseling',
    description: 'Manages counselor bookings.',
    icon: Icons.support_agent,
  ),
  safeGuarding(
    label: 'Safe Guarding',
    description: 'Manages SOS and anti-bullying records.',
    icon: Icons.shield,
  ),
  behavioralAi(
    label: 'Behavioral Diagnostics',
    description: 'Manages stress diagnostics.',
    icon: Icons.analytics_outlined,
  ),

  // --- Supply Chain & Inventory ---
  uniformStore(
    label: 'Uniform Store',
    description: 'Manages uniform sales and levels.',
    icon: Icons.checkroom,
  ),
  bookstore(
    label: 'Bookstore',
    description: 'Manages curriculum books availability.',
    icon: Icons.storefront,
  ),
  inventory(
    label: 'Equipment Inventory',
    description: 'Manages laboratory items.',
    icon: Icons.construction,
  ),

  // --- Alumni Network ---
  directory(
    label: 'Alumni Directory',
    description: 'Tracks alumni maps.',
    icon: Icons.map,
  ),
  mentorship(
    label: 'Alumni Mentorships',
    description: 'Tracks senior-junior support channels.',
    icon: Icons.record_voice_over,
  ),
  fundraising(
    label: 'Donation Drives',
    description: 'Manages fundraisers.',
    icon: Icons.volunteer_activism,
  ),

  // --- Health & Infirmary ---
  medicalRecords(
    label: 'Medical Records',
    description: 'Logs immunization and blood logs.',
    icon: Icons.medical_services,
  ),
  infirmaryLog(
    label: 'Infirmary Log',
    description: 'Tracks campus clinic log entries.',
    icon: Icons.healing,
  ),
  fitness(
    label: 'Fitness BMI Logs',
    description: 'Tracks sports physical diagnostics.',
    icon: Icons.fitbit,
  ),

  // --- System & Analytics ---
  auditLog(
    label: 'Audit Trails',
    description: 'Logs system security.',
    icon: Icons.security_update_warning,
  ),
  activityLog(
    label: 'Activity Logs',
    description: 'Logs user actions.',
    icon: Icons.history_edu,
  ),
  reports(
    label: 'Document Exports',
    description: 'Manages exports.',
    icon: Icons.download,
  ),
  analytics(
    label: 'Intelligence Analytics',
    description: 'Manages charts.',
    icon: Icons.bar_chart,
  );

  final String label;
  final String description;
  final IconData icon;

  const VedxModule({
    required this.label,
    required this.description,
    required this.icon,
  });
}
