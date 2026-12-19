
import 'package:cvmatch_app/features/profile/data/datasources/user_profile_remote_datasource.dart';
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';
import 'package:cvmatch_app/features/profile/domain/repositories/user_profile_repository.dart';

class UserProfileRepositoryImpl implements UserProfileRepository {
  final UserProfileRemoteDatasource remoteDataSource;

  UserProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<UserProfileModel> getProfile() {
    return remoteDataSource.getProfile();
  }

  @override
  Future<UserProfileModel> updateProfile(
    UserProfileModel profile,
  ) {
    return remoteDataSource.updateProfile(profile);
  }
}
