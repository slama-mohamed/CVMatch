
import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/features/auth/domain/repositories/login_repository_imp.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/datasources/login_remote_datasource.dart';
import '../../domain/entities/login_entity.dart';
import '../../domain/usecases/login_user.dart';

class LoginActions {
  final LoginUser loginUser;

  final FlutterSecureStorage storage =
      const FlutterSecureStorage();

  LoginActions()
      : loginUser = LoginUser(
          LoginRepositoryImp(
            LoginRemoteDatasource(DioClient.dio),
          ),
        );

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final user = LoginEntity(
      email: email,
      password: password,
    );

    // Authenticate and retrieve JWT
    final token = await loginUser(user);

    // Save JWT securely
    await storage.write(
      key: 'auth_token',
      value: token,
    );
  }
}
