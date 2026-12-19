
import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/features/register_page/domain/repositories/register_repository_impl.dart';

import '../../data/datasources/register_remote_datasource.dart';
import '../../domain/entities/register_entity.dart';
import '../../domain/usecases/register_user.dart';

class RegisterActions {
  final RegisterUser registerUser;

  RegisterActions()
      : registerUser = RegisterUser(
          RegisterRepositoryImpl(
            RegisterRemoteDataSource(DioClient.dio),
          ),
        );

  Future<void> register({
    required String fullName,
    required String email,
    required String password,
    String? phoneNumber,
    String? location,
    String? professionalTitle,
  }) async {
    final user = RegisterEntity(
      fullName: fullName,
      email: email,
      password: password,
      phoneNumber: phoneNumber,
      location: location,
      professionalTitle: professionalTitle,
    );

    await registerUser(user);
  }
}
