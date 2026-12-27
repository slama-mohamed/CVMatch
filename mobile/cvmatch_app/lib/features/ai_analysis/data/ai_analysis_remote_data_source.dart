import 'package:cvmatch_app/features/ai_analysis/data/analysis_details.dart';
import 'package:dio/dio.dart';

class AiAnalysisRemoteDataSource {
  final Dio dio;

  AiAnalysisRemoteDataSource(this.dio);

  Future<AnalysisDetails> analyze({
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
      // An analysis can take longer than the other requests
      options: Options(receiveTimeout: const Duration(seconds: 180)),
    );

    return AnalysisDetails.fromAiResult(response.data);
  }

  // Get a saved analysis
  Future<AnalysisDetails> getDetails(int analysisId) async {
    final response = await dio.get('/api/analyses/$analysisId');

    return AnalysisDetails.fromSaved(response.data);
  }
}
