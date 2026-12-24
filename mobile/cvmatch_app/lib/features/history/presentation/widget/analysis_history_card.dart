
import 'package:flutter/material.dart';

enum AnalysisMatchStatus { excellent, good, needsImprovement }

class AnalysisHistoryItem {
  const AnalysisHistoryItem({
    required this.id,
    required this.cvId,
    required this.cvFileName,
    required this.jobOfferId,
    required this.jobTitle,
    required this.analyzedAt,
    required this.matchScore,
  });

  final int id;
  final int cvId;
  final String cvFileName;
  final int jobOfferId;
  final String jobTitle;
  final DateTime analyzedAt;
  final int matchScore;

  factory AnalysisHistoryItem.fromJson(Map<String, dynamic> json) {
    return AnalysisHistoryItem(
      id: (json['id'] as num).toInt(),
      cvId: (json['cvId'] as num).toInt(),
      cvFileName: json['cvFileName']?.toString() ?? '',
      jobOfferId: (json['jobOfferId'] as num).toInt(),
      jobTitle: json['jobTitle']?.toString() ?? 'Untitled job offer',
      analyzedAt: DateTime.parse(json['createdAt'].toString()),
      matchScore: (json['globalScore'] as num?)?.round() ?? 0,
    );
  }

  AnalysisMatchStatus get status {
    if (matchScore >= 80) return AnalysisMatchStatus.excellent;
    if (matchScore >= 60) return AnalysisMatchStatus.good;
    return AnalysisMatchStatus.needsImprovement;
  }

  String get statusLabel => switch (status) {
    AnalysisMatchStatus.excellent => 'Excellent',
    AnalysisMatchStatus.good => 'Good',
    AnalysisMatchStatus.needsImprovement => 'Needs Improvement',
  };

  Color get statusColor => switch (status) {
    AnalysisMatchStatus.excellent => const Color(0xFF16845B),
    AnalysisMatchStatus.good => const Color(0xFFB7791F),
    AnalysisMatchStatus.needsImprovement => const Color(0xFFB54747),
  };

  Color get statusBackground => switch (status) {
    AnalysisMatchStatus.excellent => const Color(0xFFE8F6EF),
    AnalysisMatchStatus.good => const Color(0xFFFFF5E5),
    AnalysisMatchStatus.needsImprovement => const Color(0xFFFFEEEE),
  };

  String get formattedDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${months[analyzedAt.month - 1]} ${analyzedAt.day}, ${analyzedAt.year}';
  }
}

class AnalysisHistoryCard extends StatelessWidget {
  const AnalysisHistoryCard({
    super.key,
    required this.analysis,
    required this.onTap,
  });

  final AnalysisHistoryItem analysis;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE9EDF4)),
      ),
      elevation: 1,
      shadowColor: const Color(0x100F172A),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          analysis.jobTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF172033),
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          analysis.cvFileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  _MatchScoreIndicator(score: analysis.matchScore),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFFEEF1F5)),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      analysis.formattedDate,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: analysis.statusBackground,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      analysis.statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: analysis.statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: Color(0xFF94A3B8),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchScoreIndicator extends StatelessWidget {
  const _MatchScoreIndicator({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    final color = switch (score) {
      >= 80 => const Color(0xFF16845B),
      >= 60 => const Color(0xFF2563EB),
      _ => const Color(0xFFB54747),
    };

    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: (score.clamp(0, 100)) / 100,
            strokeWidth: 4,
            backgroundColor: const Color(0xFFE9EDF4),
            color: color,
          ),
          Text(
            '$score%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF273449),
            ),
          ),
        ],
      ),
    );
  }
}

class AnalysisDetailsPlaceholderPage extends StatelessWidget {
  const AnalysisDetailsPlaceholderPage({
    super.key,
    required this.analysis,
  });

  final AnalysisHistoryItem analysis;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        title: const Text(
          'Analysis Details',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: const Color(0xFFF6F8FC),
        surfaceTintColor: Colors.transparent,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxWidth: 560),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE9EDF4)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.auto_awesome_outlined,
                  size: 36,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(height: 14),
                Text(
                  analysis.jobTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF172033),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  analysis.cvFileName,
                  style: const TextStyle(color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 20),
                Text(
                  '${analysis.matchScore}% match',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Detailed CV analysis will be available here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
