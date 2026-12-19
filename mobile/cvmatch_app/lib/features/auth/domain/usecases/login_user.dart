import 'package:cvmatch_app/features/auth/domain/entities/login_entity.dart';
import 'package:cvmatch_app/features/auth/domain/repositories/login_repository.dart';

class LoginUser {
  final LoginRepository repository;

  LoginUser(this.repository);

  Future<String> call(LoginEntity user) {
    return repository.login(user);
  }
}