/// The backend envelope `{ error_code, message, success, data }`.
/// `error_code == 0` means success.
class ApiResponse {
  const ApiResponse({
    required this.errorCode,
    required this.message,
    this.data,
    this.note = '',
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) => ApiResponse(
    errorCode: (json['error_code'] as num?)?.toInt() ?? -1,
    message: (json['message'] ?? '').toString(),
    data: json['data'],
    note: (json['note'] ?? '').toString(),
  );

  final int errorCode;
  final String message;
  final dynamic data;

  /// Optional top-level `note` (the cover-letter draft sends one for the user).
  final String note;

  bool get isSuccess => errorCode == 0;
}
