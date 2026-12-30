class UploadIntent {
  final String sessionId;
  final String fileId;
  final String uploadUrl;
  final String method;
  final Map<String, dynamic> headers;
  final int? expiresIn;
  final String uploadType;
  final String key;

  const UploadIntent({
    required this.sessionId,
    required this.fileId,
    required this.uploadUrl,
    this.method = 'PUT',
    this.headers = const {},
    this.expiresIn,
    this.uploadType = 'SINGLE',
    this.key = '',
  });

  factory UploadIntent.fromJson(Map<String, dynamic> json) {
    return UploadIntent(
      sessionId: (json['sessionId'] ?? json['id'] ?? '') as String,
      fileId: (json['fileId'] ?? json['id'] ?? '') as String,
      uploadUrl: (json['uploadUrl'] ?? json['url'] ?? '') as String,
      method: (json['method'] as String?) ?? 'PUT',
      headers: json['headers'] != null
          ? Map<String, dynamic>.from(json['headers'] as Map)
          : const {},
      expiresIn: (json['expiresInSeconds'] ?? json['expiresIn']) as int?,
      uploadType: (json['uploadType'] as String?) ?? 'SINGLE',
      key: (json['storageKey'] ?? json['key'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'sessionId': sessionId,
      'fileId': fileId,
      'uploadUrl': uploadUrl,
      'method': method,
      'headers': headers,
      'uploadType': uploadType,
      if (expiresIn != null) 'expiresInSeconds': expiresIn,
      if (key.isNotEmpty) 'storageKey': key,
    };
  }
}
