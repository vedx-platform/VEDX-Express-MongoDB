class ApiResponse {
  final bool success;
  final String message;
  final int statusCode;
  final dynamic data;

  const ApiResponse({
    required this.success,
    required this.message,
    required this.statusCode,
    this.data,
  });

  factory ApiResponse.success({
    required String message,
    dynamic data,
    required int statusCode,
  }) => ApiResponse(
    success: true,
    message: message,
    statusCode: statusCode,
    data: data,
  );

  factory ApiResponse.error({
    required String message,
    required int statusCode,
  }) => ApiResponse(success: false, message: message, statusCode: statusCode);

  @override
  String toString() =>
      'ApiResponse(success: $success, statusCode: $statusCode, message: $message)';
}
