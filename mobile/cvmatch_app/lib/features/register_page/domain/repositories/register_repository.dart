import '../entities/register_entity.dart';

abstract class RegisterRepository {
  Future<void> register(RegisterEntity user);
}