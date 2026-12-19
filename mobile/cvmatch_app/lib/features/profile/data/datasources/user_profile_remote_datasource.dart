
import 'package:cvmatch_app/features/profile/data/models/user_profile_model.dart';
import 'package:dio/dio.dart';

class UserProfileRemoteDatasource {
  final Dio dio;

  UserProfileRemoteDatasource(this.dio);

  Future<UserProfileModel> getProfile() async {
    final response = await dio.get('/api/users/me');

    return UserProfileModel.fromJson(response.data);
  }

  Future<UserProfileModel> updateProfile(
    UserProfileModel profile,
  ) async {
    final response = await dio.put(
      '/api/users/me',
      data: profile.toJson(),
    );

    return UserProfileModel.fromJson(response.data);
  }
}
