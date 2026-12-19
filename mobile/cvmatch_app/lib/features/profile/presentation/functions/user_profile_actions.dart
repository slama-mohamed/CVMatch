
import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/features/profile/data/datasources/user_profile_remote_datasource.dart';
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';
import 'package:cvmatch_app/features/profile/domain/repositories/user_profile_repository_impl.dart';
import 'package:cvmatch_app/features/profile/domain/usecases/get_user_profile.dart';
import 'package:cvmatch_app/features/profile/domain/usecases/update_user_profile.dart';

class UserProfileActions {
  
  late final GetUserProfile getUserProfile;
  late final UpdateUserProfile updateUserProfile;

  UserProfileActions() {
    final datasource = UserProfileRemoteDatasource(DioClient.dio);

    final repository = UserProfileRepositoryImpl(datasource);

    getUserProfile = GetUserProfile(repository);
    updateUserProfile = UpdateUserProfile(repository);
  }

  Future<UserProfileModel> getProfile() {
    return getUserProfile();
  }

  Future<UserProfileModel> saveProfile(UserProfileModel profile) {
    return updateUserProfile(profile);
  }
}
