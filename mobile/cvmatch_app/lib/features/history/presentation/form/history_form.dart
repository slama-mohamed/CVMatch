import 'package:cvmatch_app/common/widgets/custom_bottom_navbar.dart';
import 'package:cvmatch_app/core/constants/route_name.dart';
import 'package:cvmatch_app/features/history/presentation/widget/analysis_history_card.dart';
import 'package:cvmatch_app/features/history/presentation/widget/history_filter.dart';
import 'package:cvmatch_app/features/history/presentation/widget/history_search_bar.dart';
import 'package:cvmatch_app/features/history/presentation/widget/history_statistics.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HistoryForm extends StatefulWidget {
  const HistoryForm({super.key});

  @override
  State<HistoryForm> createState() => _HistoryFormState();
}

class _HistoryFormState extends State<HistoryForm> {
  static const _background = Color(0xFFF6F8FC);

  static final _analyses = [
    AnalysisHistoryItem(
      jobTitle: 'Flutter Developer',
      companyName: 'Google',
      analyzedAt: DateTime(2026, 12, 12),
      matchScore: 94,
    ),
    AnalysisHistoryItem(
      jobTitle: 'Senior Mobile Engineer',
      companyName: 'Spotify',
      analyzedAt: DateTime(2026, 12, 9),
      matchScore: 86,
    ),
    AnalysisHistoryItem(
      jobTitle: 'Product Designer',
      companyName: 'Airbnb',
      analyzedAt: DateTime(2026, 12, 5),
      matchScore: 76,
    ),
    AnalysisHistoryItem(
      jobTitle: 'Backend Developer',
      companyName: 'Stripe',
      analyzedAt: DateTime(2026, 11, 28),
      matchScore: 68,
    ),
    AnalysisHistoryItem(
      jobTitle: 'UX Researcher',
      companyName: 'Microsoft',
      analyzedAt: DateTime(2026, 11, 21),
      matchScore: 52,
    ),
    AnalysisHistoryItem(
      jobTitle: 'Data Analyst',
      companyName: 'Notion',
      analyzedAt: DateTime(2026, 11, 14),
      matchScore: 41,
    ),
  ];

  String _searchQuery = '';
  HistoryFilterOption _selectedFilter = HistoryFilterOption.all;

  @override
  Widget build(BuildContext context) {
    final filteredAnalyses = _analyses.where(_matchesCurrentSearch).toList();
    final averageScore =
        (_analyses.fold<int>(0, (total, item) => total + item.matchScore) /
                _analyses.length)
            .round();
    final bestMatch = _analyses
        .map((item) => item.matchScore)
        .reduce((first, second) => first > second ? first : second);

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analysis History',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 2),
            Text(
              'Track your previous CV analyses',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF64748B),
              ),
            ),
          ],
        ),
        toolbarHeight: 76,
        backgroundColor: _background,
        surfaceTintColor: Colors.transparent,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HistoryStatistics(
                    totalAnalyses: _analyses.length,
                    averageScore: averageScore,
                    bestMatchScore: bestMatch,
                  ),
                  const SizedBox(height: 22),
                  HistorySearchBar(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                  const SizedBox(height: 14),
                  HistoryFilter(
                    selectedFilter: _selectedFilter,
                    onSelected: (filter) {
                      setState(() => _selectedFilter = filter);
                    },
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Recent analyses',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF172033),
                          ),
                        ),
                      ),
                      Text(
                        '${filteredAnalyses.length} results',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (filteredAnalyses.isEmpty)
                    _buildEmptyState()
                  else
                    ...filteredAnalyses.map(
                      (analysis) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: AnalysisHistoryCard(
                          analysis: analysis,
                          onTap: () => _openAnalysisDetails(context, analysis),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 1) {
            context.goNamed(RouteName.historyPageName);
          } else if (index == 2) {
            context.goNamed(RouteName.profilePageName);
          }
        },
      ),
    );
  }

  bool _matchesCurrentSearch(AnalysisHistoryItem analysis) {
    final query = _searchQuery.trim().toLowerCase();
    final matchesQuery =
        query.isEmpty ||
        analysis.jobTitle.toLowerCase().contains(query) ||
        analysis.companyName.toLowerCase().contains(query);
    final matchesFilter = switch (_selectedFilter) {
      HistoryFilterOption.all => true,
      HistoryFilterOption.excellent =>
        analysis.status == AnalysisMatchStatus.excellent,
      HistoryFilterOption.good => analysis.status == AnalysisMatchStatus.good,
      HistoryFilterOption.needsImprovement =>
        analysis.status == AnalysisMatchStatus.needsImprovement,
    };

    return matchesQuery && matchesFilter;
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE9EDF4)),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off_rounded, size: 36, color: Color(0xFF94A3B8)),
          SizedBox(height: 12),
          Text(
            'No analyses found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF273449),
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Try another search or filter.',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  void _openAnalysisDetails(
    BuildContext context,
    AnalysisHistoryItem analysis,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AnalysisDetailsPlaceholderPage(analysis: analysis),
      ),
    );
  }
}
