
import 'package:cvmatch_app/core/network/dio_client.dart';
import 'package:cvmatch_app/features/history/data/datasource/history_remote_data_source.dart';
import 'package:cvmatch_app/features/history/presentation/widget/analysis_history_card.dart';

class HistoryActions {
  static final HistoryRemoteDataSource _dataSource =
      HistoryRemoteDataSource(DioClient.dio);

  // Get all analyses
  static Future<List<AnalysisHistoryItem>> getAnalysisHistory() async {
    return await _dataSource.getAnalysisHistory();
  }
}
