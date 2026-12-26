import 'package:cvmatch_app/core/network/dio_client.dart';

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
}
