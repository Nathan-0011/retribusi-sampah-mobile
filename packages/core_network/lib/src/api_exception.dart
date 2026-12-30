import 'package:dio/dio.dart';

/// Wrapper error dari backend Laravel (JsonResource format).
/// Backend mengirim: { "message": "...", "errors": {...} }
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? errors;

  const ApiException({
    required this.statusCode,
    required this.message,
    this.errors,
  });

  factory ApiException.fromDioError(DioException e) {
    final data = e.response?.data;
    return ApiException(
      statusCode: e.response?.statusCode ?? 0,
      message: data?['message'] ?? e.message ?? 'Terjadi kesalahan',
      errors: data?['errors'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() => 'ApiException($statusCode): $message';
}
