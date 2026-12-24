
import 'package:dio/dio.dart';

import '../../presentation/widget/analysis_history_card.dart';

class HistoryRemoteDataSource {
  final Dio dio;

  HistoryRemoteDataSource(this.dio);

  // Get all analyses of the authenticated user
  Future<List<AnalysisHistoryItem>> getAnalysisHistory() async {
    final response = await dio.get('/api/analyses');

    final List<dynamic> data = response.data;

    return data
        .map((json) => AnalysisHistoryItem.fromJson(json))
        .toList();
  }
}
