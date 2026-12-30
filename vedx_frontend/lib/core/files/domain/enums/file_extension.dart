/// Canonical, consistent file extension enum used across all layers of VEDX.
enum FileExtension {
  // Images
  jpg('jpg'),
  jpeg('jpeg'),
  png('png'),
  webp('webp'),
  gif('gif'),
  svg('svg'),
  bmp('bmp'),
  tiff('tiff'),

  // Documents
  pdf('pdf'),
  doc('doc'),
  docx('docx'),
  xls('xls'),
  xlsx('xlsx'),
  ppt('ppt'),
  pptx('pptx'),
  txt('txt'),

  // Videos
  mp4('mp4'),
  mov('mov'),
  webm('webm'),
  avi('avi'),

  // Audio
  mp3('mp3'),
  wav('wav'),
  ogg('ogg'),

  // Archives
  zip('zip'),
  rar('rar'),

  // Unknown fallback
  unknown('unknown');

  final String value;
  const FileExtension(this.value);

  /// Canonical MIME type corresponding to this extension.
  String get mimeType {
    switch (this) {
      case FileExtension.jpg:
      case FileExtension.jpeg:
        return 'image/jpeg';
      case FileExtension.png:
        return 'image/png';
      case FileExtension.webp:
        return 'image/webp';
      case FileExtension.gif:
        return 'image/gif';
      case FileExtension.svg:
        return 'image/svg+xml';
      case FileExtension.bmp:
        return 'image/bmp';
      case FileExtension.tiff:
        return 'image/tiff';
      case FileExtension.pdf:
        return 'application/pdf';
      case FileExtension.doc:
        return 'application/msword';
      case FileExtension.docx:
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case FileExtension.xls:
        return 'application/vnd.ms-excel';
      case FileExtension.xlsx:
        return 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
      case FileExtension.ppt:
        return 'application/vnd.ms-powerpoint';
      case FileExtension.pptx:
        return 'application/vnd.openxmlformats-officedocument.presentationml.presentation';
      case FileExtension.txt:
        return 'text/plain';
      case FileExtension.mp4:
        return 'video/mp4';
      case FileExtension.mov:
        return 'video/quicktime';
      case FileExtension.webm:
        return 'video/webm';
      case FileExtension.avi:
        return 'video/x-msvideo';
      case FileExtension.mp3:
        return 'audio/mpeg';
      case FileExtension.wav:
        return 'audio/wav';
      case FileExtension.ogg:
        return 'audio/ogg';
      case FileExtension.zip:
        return 'application/zip';
      case FileExtension.rar:
        return 'application/x-rar-compressed';
      case FileExtension.unknown:
        return 'application/octet-stream';
    }
  }

  bool get isImage =>
      this == FileExtension.jpg ||
      this == FileExtension.jpeg ||
      this == FileExtension.png ||
      this == FileExtension.webp ||
      this == FileExtension.gif ||
      this == FileExtension.svg ||
      this == FileExtension.bmp ||
      this == FileExtension.tiff;

  bool get isVideo =>
      this == FileExtension.mp4 ||
      this == FileExtension.mov ||
      this == FileExtension.webm ||
      this == FileExtension.avi;

  bool get isDocument =>
      this == FileExtension.pdf ||
      this == FileExtension.doc ||
      this == FileExtension.docx ||
      this == FileExtension.xls ||
      this == FileExtension.xlsx ||
      this == FileExtension.ppt ||
      this == FileExtension.pptx ||
      this == FileExtension.txt;

  bool get isAudio =>
      this == FileExtension.mp3 ||
      this == FileExtension.wav ||
      this == FileExtension.ogg;

  bool get isArchive =>
      this == FileExtension.zip ||
      this == FileExtension.rar;

  static FileExtension fromExtension(String? ext) {
    if (ext == null || ext.isEmpty) return FileExtension.unknown;
    final clean = ext.replaceAll('.', '').toLowerCase().trim();
    for (final e in FileExtension.values) {
      if (e.value == clean) return e;
    }
    return FileExtension.unknown;
  }

  static FileExtension fromFileName(String? fileName) {
    if (fileName == null || !fileName.contains('.')) return FileExtension.unknown;
    final ext = fileName.split('.').last.toLowerCase().trim();
    return fromExtension(ext);
  }

  static FileExtension fromMime(String? mime) {
    if (mime == null || mime.isEmpty) return FileExtension.unknown;
    final clean = mime.toLowerCase().trim();
    switch (clean) {
      case 'image/jpeg':
      case 'image/jpg':
        return FileExtension.jpg;
      case 'image/png':
        return FileExtension.png;
      case 'image/webp':
        return FileExtension.webp;
      case 'image/gif':
        return FileExtension.gif;
      case 'image/svg+xml':
        return FileExtension.svg;
      case 'image/bmp':
        return FileExtension.bmp;
      case 'image/tiff':
        return FileExtension.tiff;
      case 'application/pdf':
        return FileExtension.pdf;
      case 'application/msword':
        return FileExtension.doc;
      case 'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
        return FileExtension.docx;
      case 'application/vnd.ms-excel':
        return FileExtension.xls;
      case 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet':
        return FileExtension.xlsx;
      case 'application/vnd.ms-powerpoint':
        return FileExtension.ppt;
      case 'application/vnd.openxmlformats-officedocument.presentationml.presentation':
        return FileExtension.pptx;
      case 'text/plain':
        return FileExtension.txt;
      case 'video/mp4':
        return FileExtension.mp4;
      case 'video/quicktime':
        return FileExtension.mov;
      case 'video/webm':
        return FileExtension.webm;
      case 'video/x-msvideo':
        return FileExtension.avi;
      case 'audio/mpeg':
      case 'audio/mp3':
        return FileExtension.mp3;
      case 'audio/wav':
        return FileExtension.wav;
      case 'audio/ogg':
        return FileExtension.ogg;
      case 'application/zip':
      case 'application/x-zip-compressed':
        return FileExtension.zip;
      case 'application/x-rar-compressed':
        return FileExtension.rar;
      default:
        return FileExtension.unknown;
    }
  }
}
