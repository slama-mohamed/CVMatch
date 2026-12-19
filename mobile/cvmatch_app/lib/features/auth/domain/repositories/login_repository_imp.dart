
import 'package:cvmatch_app/features/auth/data/datasources/login_remote_datasource.dart';
import 'package:cvmatch_app/features/auth/data/models/login_request_model.dart';
import 'package:cvmatch_app/features/auth/domain/entities/login_entity.dart';
import 'package:cvmatch_app/features/auth/domain/repositories/login_repository.dart';

class LoginRepositoryImp implements LoginRepository {

  final LoginRemoteDatasource remoteDataSource;

  LoginRepositoryImp(this.remoteDataSource);

  @override
  Future<String> login(LoginEntity user) async {
    final request = LoginRequestModel(
      email: user.email,
      password: user.password,
    );

    final token = await remoteDataSource.login(request);

    return token;
  }
}
