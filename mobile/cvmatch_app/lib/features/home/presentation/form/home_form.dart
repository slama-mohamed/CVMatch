import 'package:cvmatch_app/common/widgets/custom_bottom_navbar.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/ai_analysis/presentation/page/analysis_details_page.dart';
import 'package:cvmatch_app/features/history/presentation/widget/analysis_history_card.dart';
import 'package:cvmatch_app/features/home/presentation/functions/home_actions.dart';
import 'package:cvmatch_app/features/home/presentation/widget/home_header.dart';
import 'package:cvmatch_app/features/home/presentation/widget/home_statistics.dart';
import 'package:cvmatch_app/features/home/presentation/widget/quick_access_card.dart';
import 'package:cvmatch_app/features/home/presentation/widget/recent_analyses.dart';
import 'package:cvmatch_app/features/home/presentation/widget/start_analysis_card.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeForm extends StatefulWidget {
  const HomeForm({super.key});

  @override
  State<HomeForm> createState() => _HomeFormState();
}

class _HomeFormState extends State<HomeForm> {
  static const _background = Color(0xFFF6F8FC);

  HomeData? _data;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadHome();
  }

  Future<void> _loadHome() async {
    try {
      final data = await HomeActions.loadHome();

      if (!mounted) return;
      setState(() {
        _data = data;
        _hasError = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _hasError = true);
    }
  }

  // Open a page, then refresh the numbers when the user comes back
  Future<void> _openAndRefresh(String routeName) async {
    await context.pushNamed(routeName);

    if (mounted) await _loadHome();
  }

  void _openAnalysisDetails(AnalysisHistoryItem analysis) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnalysisDetailsPage.saved(analysis.id),
      ),
    );
  }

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
          userName: _data?.firstName ?? '',
          onProfileTap: () => context.goNamed(RouteName.profilePageName),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: RefreshIndicator(
              onRefresh: _loadHome,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StartAnalysisCard(
                      onStartAnalysis: () =>
                          _openAndRefresh(RouteName.aiAnalysisPage),
                    ),
                    const SizedBox(height: 24),
                    ..._buildActivity(),
                    const SizedBox(height: 24),
                    _buildSectionTitle('Quick access'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: QuickAccessCard(
                            title: 'My CVs',
                            subtitle: 'Manage your resumes',
                            icon: Icons.description_outlined,
                            onTap: () => _openAndRefresh(RouteName.myCvsPage),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuickAccessCard(
                            title: 'History',
                            subtitle: 'Review your past analyses',
                            icon: Icons.history_rounded,
                            onTap: () =>
                                context.goNamed(RouteName.historyPageName),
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
      ),
      bottomNavigationBar: const CustomBottomNavBar(currentIndex: 0),
    );
  }

  // Statistics and recent analyses, or a loading / error message
  List<Widget> _buildActivity() {
    if (_hasError) {
      return [
        const Text(
          'Unable to load your activity.',
          textAlign: TextAlign.center,
        ),
        TextButton(
          onPressed: () {
            setState(() => _hasError = false);
            _loadHome();
          },
          child: const Text('Retry'),
        ),
      ];
    }

    final data = _data;

    if (data == null) {
      return const [
        Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    return [
      _buildSectionTitle('Your activity'),
      const SizedBox(height: 12),
      HomeStatistics(
        totalAnalyses: data.analyses.length,
        averageMatchScore: data.averageScore,
        cvsUploaded: data.cvCount,
      ),
      const SizedBox(height: 26),
      RecentAnalyses(
        analyses: data.analyses.take(3).toList(),
        onViewAll: () => context.goNamed(RouteName.historyPageName),
        onAnalysisTap: _openAnalysisDetails,
      ),
    ];
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Color(0xFF172033),
      ),
    );
  }
}
