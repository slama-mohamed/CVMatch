import 'package:flutter/material.dart';

class HistoryStatistics extends StatelessWidget {
  const HistoryStatistics({
    super.key,
    required this.totalAnalyses,
    required this.averageScore,
    required this.bestMatchScore,
  });

  final int totalAnalyses;
  final int averageScore;
  final int bestMatchScore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatisticCard(
            icon: Icons.analytics_outlined,
            label: 'Total Analyses',
            value: '$totalAnalyses',
            iconColor: const Color(0xFF2563EB),
            iconBackground: const Color(0xFFEAF1FF),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatisticCard(
            icon: Icons.track_changes_rounded,
            label: 'Average Match Score',
            value: '$averageScore%',
            iconColor: const Color(0xFF16845B),
            iconBackground: const Color(0xFFE8F6EF),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatisticCard(
            icon: Icons.emoji_events_outlined,
            label: 'Best Match',
            value: '$bestMatchScore%',
            iconColor: const Color(0xFFB7791F),
            iconBackground: const Color(0xFFFFF5E5),
          ),
        ),
      ],
    );
  }
}

class _StatisticCard extends StatelessWidget {
  const _StatisticCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
    required this.iconBackground,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 124),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDF4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x080F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: Color(0xFF172033),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              height: 1.2,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}
