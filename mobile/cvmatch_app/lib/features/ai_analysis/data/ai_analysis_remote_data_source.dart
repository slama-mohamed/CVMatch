
import 'package:dio/dio.dart';

class AiAnalysisRemoteDataSource {
  final Dio dio;

  AiAnalysisRemoteDataSource(this.dio);

  Future<Map<String, dynamic>> analyze({
    required int cvId,
    required String jobText,
    required String language,
    bool useLlm = false,
  }) async {
    final response = await dio.post(
      '/api/analyses',
      data: {
        'cvId': cvId,
        'jobText': jobText,
        'language': language,
        'useLlm': useLlm,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }
}
