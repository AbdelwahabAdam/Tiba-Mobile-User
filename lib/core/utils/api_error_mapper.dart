import 'package:dio/dio.dart';

class ApiErrorMapper {
  static String message(Object error, {String fallback = 'Unexpected error'}) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final explicit =
            data['message'] ?? data['error'] ?? data['detail'] ?? data['title'];
        if (explicit is String && explicit.trim().isNotEmpty) {
          return explicit;
        }
      }
      if (data is String && data.trim().isNotEmpty) {
        return data;
      }
      if (error.message != null && error.message!.trim().isNotEmpty) {
        return error.message!;
      }
    }
    return fallback;
  }
}
