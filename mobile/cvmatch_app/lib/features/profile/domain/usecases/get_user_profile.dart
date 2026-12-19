
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';
import 'package:cvmatch_app/features/profile/domain/repositories/user_profile_repository.dart';

class GetUserProfile {
  final UserProfileRepository repository;

  GetUserProfile(this.repository);

  Future<UserProfileModel> call() {
    return repository.getProfile();
  }
}
