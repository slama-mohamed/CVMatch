import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/features/ai_analysis/data/ai_analysis_remote_data_source.dart';
import 'package:cvmatch_app/features/ai_analysis/data/analysis_details.dart';

class AiAnalysisActions {
  static final AiAnalysisRemoteDataSource _dataSource =
      AiAnalysisRemoteDataSource(DioClient.dio);

  static Future<AnalysisDetails> analyze({
    required int cvId,
    required String jobText,
    required String language,
    bool useLlm = false,
  }) async {
    return await _dataSource.analyze(
      cvId: cvId,
      jobText: jobText,
      language: language,
      useLlm: useLlm,
    );
  }

  static Future<AnalysisDetails> getDetails(int analysisId) async {
    return await _dataSource.getDetails(analysisId);
  }
}
