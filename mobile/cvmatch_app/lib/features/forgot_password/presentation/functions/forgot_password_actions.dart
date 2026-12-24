import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:dio/dio.dart';

class ForgotPasswordActions {
  static Future<void> sendCode({required String email}) async {
    await DioClient.dio.post(
      '/api/auth/forgot-password',
      data: {'email': email},
    );
  }

  static Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await DioClient.dio.post(
      '/api/auth/reset-password',
      data: {'email': email, 'code': code, 'newPassword': newPassword},
    );
  }

  // Message to show to the user when a request fails
  static String errorMessage(DioException error) {
    final data = error.response?.data;

    if (error.response?.statusCode == 400 &&
        data is Map &&
        data['message'] is String) {
      return data['message'] as String;
    }

    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError =>
        'Connection problem. Check your network.',
      _ => 'Something went wrong. Please try again.',
    };
  }
}
