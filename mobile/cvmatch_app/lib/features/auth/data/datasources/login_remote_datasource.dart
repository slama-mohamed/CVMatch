
import 'package:cvmatch_app/core/constants/end_point_url_constant.dart';
import 'package:cvmatch_app/features/auth/data/models/login_request_model.dart';
import 'package:dio/dio.dart';


class LoginRemoteDatasource {

  final Dio dio;
  LoginRemoteDatasource(this.dio);

  Future<void> login(LoginRequestModel request) async {
   await dio.post(
      EndPointUrlConstant.loginUrl,
      data: request.toJson()
   );}


}