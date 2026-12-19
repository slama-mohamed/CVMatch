import 'package:cvmatch_app/core/network/dio_client.dart';

class ChangePasswordActions {
  static Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await DioClient.dio.put(
      '/api/users/me/password',
      data: {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      },
    );
  }
}