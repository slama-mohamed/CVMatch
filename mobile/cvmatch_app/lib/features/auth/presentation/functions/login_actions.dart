import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/features/auth/domain/repositories/login_repository_imp.dart';

import '../../data/datasources/login_remote_datasource.dart';
import '../../domain/entities/login_entity.dart';
import '../../domain/usecases/login_user.dart';

class LoginActions {
  final LoginUser loginUser;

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

    await loginUser(user);
  }
}
