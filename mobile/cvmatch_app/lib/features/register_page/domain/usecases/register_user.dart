import '../entities/register_entity.dart';
import '../repositories/register_repository.dart';

class RegisterUser {
  final RegisterRepository repository;

  RegisterUser(this.repository);

  Future<void> call(RegisterEntity user) async {
    await repository.register(user);
  }
}