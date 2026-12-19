
import 'package:cvmatch_app/features/register_page/data/datasources/register_remote_datasource.dart';
import 'package:cvmatch_app/features/register_page/data/models/register_request_model.dart';

import '../../domain/entities/register_entity.dart';
import '../../domain/repositories/register_repository.dart';

class RegisterRepositoryImpl implements RegisterRepository {
  final RegisterRemoteDataSource remoteDataSource;

  RegisterRepositoryImpl(this.remoteDataSource);

  @override
  Future<void> register(RegisterEntity user) async {
    final request = RegisterRequestModel(
      fullName: user.fullName,
      email: user.email,
      password: user.password,
      phoneNumber: user.phoneNumber,
      location: user.location,
      professionalTitle: user.professionalTitle,
    );

    await remoteDataSource.register(request);
  }
}
