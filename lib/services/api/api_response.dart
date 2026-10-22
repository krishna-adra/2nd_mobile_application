/// The backend envelope `{ error_code, message, success, data }`.
/// `error_code == 0` means success.
class ApiResponse {
  const ApiResponse({
    required this.errorCode,
    required this.message,
    this.data,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) => ApiResponse(
    errorCode: (json['error_code'] as num?)?.toInt() ?? -1,
    message: (json['message'] ?? '').toString(),
    data: json['data'],
  );

  final int errorCode;
  final String message;
  final dynamic data;

  bool get isSuccess => errorCode == 0;
}
