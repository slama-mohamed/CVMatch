
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';

abstract class UserProfileRepository {
  Future<UserProfileModel> getProfile();

  Future<UserProfileModel> updateProfile(
    UserProfileModel profile,
  );
}
