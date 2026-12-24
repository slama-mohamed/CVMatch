
import 'package:cvmatch_app/common/widgets/custom_bottom_navbar.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/history/presentation/widget/analysis_history_card.dart';
import 'package:cvmatch_app/features/home/presentation/widget/home_header.dart';
import 'package:cvmatch_app/features/home/presentation/widget/home_statistics.dart';
import 'package:cvmatch_app/features/home/presentation/widget/quick_access_card.dart';
import 'package:cvmatch_app/features/home/presentation/widget/recent_analyses.dart';
import 'package:cvmatch_app/features/home/presentation/widget/start_analysis_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeForm extends StatelessWidget {
  const HomeForm({super.key});

  static const _background = Color(0xFFF6F8FC);

  // Temporary sample data
  static final _recentAnalyses = [
    AnalysisHistoryItem(
      id: 1,
      cvId: 1,
      cvFileName: 'Mohamed_CV.pdf',
      jobOfferId: 1,
      jobTitle: 'Flutter Developer',
      analyzedAt: DateTime(2026, 12, 12),
      matchScore: 94,
    ),
    AnalysisHistoryItem(
      id: 2,
      cvId: 1,
      cvFileName: 'Mohamed_CV.pdf',
      jobOfferId: 2,
      jobTitle: 'Senior Mobile Engineer',
      analyzedAt: DateTime(2026, 12, 9),
      matchScore: 86,
    ),
    AnalysisHistoryItem(
      id: 3,
      cvId: 1,
      cvFileName: 'Mohamed_CV.pdf',
      jobOfferId: 3,
      jobTitle: 'Product Designer',
      analyzedAt: DateTime(2026, 12, 5),
      matchScore: 76,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 20,
        toolbarHeight: 86,
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
        title: HomeHeader(
          userName: 'Mohamed',
          onProfileTap: () =>
              context.goNamed(RouteName.profilePageName),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StartAnalysisCard(
                    onStartAnalysis: () {
                      context.push('/ai-analysis');
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Your activity',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF172033),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const HomeStatistics(
                    totalAnalyses: 12,
                    averageMatchScore: 78,
                    cvsUploaded: 3,
                  ),
                  const SizedBox(height: 26),
                  RecentAnalyses(
                    analyses: _recentAnalyses,
                    onViewAll: () =>
                        context.goNamed(RouteName.historyPageName),
                    onAnalysisTap: (analysis) =>
                        _openAnalysisDetails(context, analysis),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Quick access',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF172033),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: QuickAccessCard(
                          title: 'My CVs',
                          subtitle: 'Manage your resumes',
                          icon: Icons.description_outlined,
                          onTap: () =>
                              _showUnavailable(context, 'CV library'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: QuickAccessCard(
                          title: 'Job Offers',
                          subtitle: 'Explore opportunities',
                          icon: Icons.work_outline_rounded,
                          onTap: () =>
                              _showUnavailable(context, 'Job offers'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 0,
      ),
    );
  }

  void _showUnavailable(BuildContext context, String destination) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$destination is not available yet.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _openAnalysisDetails(
    BuildContext context,
    AnalysisHistoryItem analysis,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AnalysisDetailsPlaceholderPage(analysis: analysis),
      ),
    );
  }
}
