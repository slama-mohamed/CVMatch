
import 'package:cvmatch_app/core/constants/end_point_url_constant.dart';
import 'package:dio/dio.dart';
import '../models/register_request_model.dart';

class RegisterRemoteDataSource {
  final Dio dio;

  RegisterRemoteDataSource(this.dio);

  Future<void> register(RegisterRequestModel request) async {
    await dio.post(
      EndPointUrlConstant.registerUrl,
      data: request.toJson(),
    );
  }
}
