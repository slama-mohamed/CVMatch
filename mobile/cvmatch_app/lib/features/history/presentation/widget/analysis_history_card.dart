
import 'package:flutter/material.dart';

/// Level of a score, with its label and colors
enum AnalysisMatchStatus {
  excellent('Excellent', Color(0xFF16845B), Color(0xFFE8F6EF)),
  good('Good', Color(0xFF2563EB), Color(0xFFEAF1FF)),
  needsImprovement('Needs Improvement', Color(0xFFB54747), Color(0xFFFFEEEE));

  const AnalysisMatchStatus(this.label, this.color, this.background);

  final String label;
  final Color color;
  final Color background;

  static AnalysisMatchStatus fromScore(int score) {
    if (score >= 80) return excellent;
    if (score >= 60) return good;
    return needsImprovement;
  }
}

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

  AnalysisMatchStatus get status => AnalysisMatchStatus.fromScore(matchScore);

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
                      color: analysis.status.background,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      analysis.status.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: analysis.status.color,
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
    final color = AnalysisMatchStatus.fromScore(score).color;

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
