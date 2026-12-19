
import 'package:cvmatch_app/core/constants/end_point_url_constant.dart';
import 'package:cvmatch_app/features/auth/data/models/login_request_model.dart';
import 'package:dio/dio.dart';

class LoginRemoteDatasource {
  final Dio dio;

  LoginRemoteDatasource(this.dio);

  Future<String> login(LoginRequestModel request) async {
    final response = await dio.post(
      EndPointUrlConstant.loginUrl,
      data: request.toJson(),
    );

    final token = response.data['token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('JWT token not found in response');
    }

    return token.toString();
  }
}
