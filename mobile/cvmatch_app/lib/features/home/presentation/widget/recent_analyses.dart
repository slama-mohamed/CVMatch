import 'package:cvmatch_app/features/history/presentation/widget/analysis_history_card.dart';
import 'package:flutter/material.dart';

class RecentAnalyses extends StatelessWidget {
  const RecentAnalyses({
    super.key,
    required this.analyses,
    required this.onViewAll,
    required this.onAnalysisTap,
  });

  final List<AnalysisHistoryItem> analyses;
  final VoidCallback onViewAll;
  final ValueChanged<AnalysisHistoryItem> onAnalysisTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
            TextButton(
              onPressed: onViewAll,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (analyses.isEmpty)
          const Text(
            'No analyses yet. Start your first one above!',
            style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
          ),
        for (final analysis in analyses)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: AnalysisHistoryCard(
              analysis: analysis,
              onTap: () => onAnalysisTap(analysis),
            ),
          ),
      ],
    );
  }
}
