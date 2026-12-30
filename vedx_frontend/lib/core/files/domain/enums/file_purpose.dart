/// Canonical file purpose aligned 1:1 with VEDX backend FilePurpose policy engine.
enum FilePurpose {
  userAvatar('USER_AVATAR'),
  userDocument('USER_DOCUMENT'),
  organizationLogo('ORGANIZATION_LOGO'),
  organizationCover('ORGANIZATION_COVER'),
  campusLogo('CAMPUS_LOGO'),
  campusCover('CAMPUS_COVER'),
  academicLectureMedia('ACADEMIC_LECTURE_MEDIA'),
  academicStudyMaterial('ACADEMIC_STUDY_MATERIAL'),
  academicAssignmentBrief('ACADEMIC_ASSIGNMENT_BRIEF'),
  communicationAnnouncement('COMMUNICATION_ANNOUNCEMENT'),
  commerceProductImage('COMMERCE_PRODUCT_IMAGE'),
  tempImportExport('TEMP_IMPORT_EXPORT'),
  generalAttachment('GENERAL_ATTACHMENT');

  final String value;
  const FilePurpose(this.value);

  static FilePurpose fromValue(String? val) {
    if (val == null) return FilePurpose.generalAttachment;
    return FilePurpose.values.firstWhere(
      (e) => e.value == val.toUpperCase(),
      orElse: () => FilePurpose.generalAttachment,
    );
  }
}
