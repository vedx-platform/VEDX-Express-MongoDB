import '../enums/file_extension.dart';
import '../enums/file_purpose.dart';

class FilePurposeConfig {
  final FilePurpose purpose;
  final int maxSizeBytes;
  final List<FileExtension> allowedExtensions;
  final int maxBulkFiles;
  final bool isImage;
  final String label;

  const FilePurposeConfig({
    required this.purpose,
    required this.maxSizeBytes,
    required this.allowedExtensions,
    this.maxBulkFiles = 1,
    this.isImage = false,
    required this.label,
  });

  int get maxSizeMB => (maxSizeBytes / (1024 * 1024)).ceil();

  List<String> get allowedExtensionStrings =>
      allowedExtensions.map((e) => e.value).toList();

  List<String> get allowedMimeTypes =>
      allowedExtensions.map((e) => e.mimeType).toSet().toList();

  static const Map<FilePurpose, FilePurposeConfig> _registry = {
    FilePurpose.userAvatar: FilePurposeConfig(
      purpose: FilePurpose.userAvatar,
      maxSizeBytes: 2 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
      ],
      maxBulkFiles: 1,
      isImage: true,
      label: 'Avatar',
    ),
    FilePurpose.userDocument: FilePurposeConfig(
      purpose: FilePurpose.userDocument,
      maxSizeBytes: 25 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.pdf,
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.doc,
        FileExtension.docx,
      ],
      maxBulkFiles: 1,
      label: 'User Document',
    ),
    FilePurpose.organizationLogo: FilePurposeConfig(
      purpose: FilePurpose.organizationLogo,
      maxSizeBytes: 5 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
        FileExtension.svg,
      ],
      maxBulkFiles: 1,
      isImage: true,
      label: 'Organization Logo',
    ),
    FilePurpose.organizationCover: FilePurposeConfig(
      purpose: FilePurpose.organizationCover,
      maxSizeBytes: 10 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
      ],
      maxBulkFiles: 5,
      isImage: true,
      label: 'Cover Images',
    ),
    FilePurpose.campusLogo: FilePurposeConfig(
      purpose: FilePurpose.campusLogo,
      maxSizeBytes: 5 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
        FileExtension.svg,
      ],
      maxBulkFiles: 1,
      isImage: true,
      label: 'Campus Logo',
    ),
    FilePurpose.campusCover: FilePurposeConfig(
      purpose: FilePurpose.campusCover,
      maxSizeBytes: 10 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
      ],
      maxBulkFiles: 5,
      isImage: true,
      label: 'Campus Cover Images',
    ),
    FilePurpose.academicLectureMedia: FilePurposeConfig(
      purpose: FilePurpose.academicLectureMedia,
      maxSizeBytes: 500 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.mp4,
        FileExtension.mov,
        FileExtension.webm,
        FileExtension.pdf,
      ],
      maxBulkFiles: 1,
      label: 'Lecture Media',
    ),
    FilePurpose.academicStudyMaterial: FilePurposeConfig(
      purpose: FilePurpose.academicStudyMaterial,
      maxSizeBytes: 100 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.pdf,
        FileExtension.doc,
        FileExtension.docx,
        FileExtension.ppt,
        FileExtension.pptx,
        FileExtension.xls,
        FileExtension.xlsx,
        FileExtension.txt,
      ],
      maxBulkFiles: 10,
      label: 'Study Materials',
    ),
    FilePurpose.academicAssignmentBrief: FilePurposeConfig(
      purpose: FilePurpose.academicAssignmentBrief,
      maxSizeBytes: 50 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.pdf,
        FileExtension.doc,
        FileExtension.docx,
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
        FileExtension.zip,
      ],
      maxBulkFiles: 5,
      label: 'Assignment Attachments',
    ),
    FilePurpose.communicationAnnouncement: FilePurposeConfig(
      purpose: FilePurpose.communicationAnnouncement,
      maxSizeBytes: 25 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.pdf,
        FileExtension.doc,
        FileExtension.docx,
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
      ],
      maxBulkFiles: 5,
      label: 'Announcement Attachments',
    ),
    FilePurpose.commerceProductImage: FilePurposeConfig(
      purpose: FilePurpose.commerceProductImage,
      maxSizeBytes: 5 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
      ],
      maxBulkFiles: 5,
      isImage: true,
      label: 'Product Images',
    ),
    FilePurpose.tempImportExport: FilePurposeConfig(
      purpose: FilePurpose.tempImportExport,
      maxSizeBytes: 50 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.xls,
        FileExtension.xlsx,
        FileExtension.txt,
      ],
      maxBulkFiles: 1,
      label: 'Batch Import/Export',
    ),
    FilePurpose.generalAttachment: FilePurposeConfig(
      purpose: FilePurpose.generalAttachment,
      maxSizeBytes: 25 * 1024 * 1024,
      allowedExtensions: [
        FileExtension.pdf,
        FileExtension.doc,
        FileExtension.docx,
        FileExtension.jpg,
        FileExtension.jpeg,
        FileExtension.png,
        FileExtension.webp,
        FileExtension.zip,
      ],
      maxBulkFiles: 5,
      label: 'General Attachment',
    ),
  };

  static FilePurposeConfig of(FilePurpose purpose) {
    return _registry[purpose] ??
        FilePurposeConfig(
          purpose: purpose,
          maxSizeBytes: 25 * 1024 * 1024,
          allowedExtensions: [
            FileExtension.jpg,
            FileExtension.jpeg,
            FileExtension.png,
            FileExtension.pdf,
          ],
          label: 'File',
        );
  }
}
