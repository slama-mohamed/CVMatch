
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';
import 'package:cvmatch_app/features/profile/domain/repositories/user_profile_repository.dart';

class UpdateUserProfile {
  final UserProfileRepository repository;

  UpdateUserProfile(this.repository);

  Future<UserProfileModel> call(UserProfileModel profile) {
    return repository.updateProfile(profile);
  }
}
