import 'package:cvmatch_app/features/cvs/functions/cv_actions.dart';
import 'package:cvmatch_app/features/history/presentation/functions/cv_actions.dart';
import 'package:cvmatch_app/features/history/presentation/widget/analysis_history_card.dart';
import 'package:cvmatch_app/features/profile/presentation/functions/user_profile_actions.dart';

/// Everything the home page shows about the connected user
class HomeData {
  const HomeData({
    required this.firstName,
    required this.analyses,
    required this.cvCount,
  });

  final String firstName;

  /// Newest first
  final List<AnalysisHistoryItem> analyses;
  final int cvCount;

  int get averageScore {
    if (analyses.isEmpty) return 0;

    final total = analyses.fold<int>(0, (sum, item) => sum + item.matchScore);
    return (total / analyses.length).round();
  }
}

class HomeActions {
  // The three requests are sent at the same time
  static Future<HomeData> loadHome() async {
    final (profile, analyses, cvs) = await (
      UserProfileActions().getProfile(),
      HistoryActions.getAnalysisHistory(),
      CvActions.getMyCvs(),
    ).wait;

    return HomeData(
      firstName: profile.fullName.trim().split(RegExp(r'\s+')).first,
      analyses: analyses,
      cvCount: cvs.length,
    );
  }
}
