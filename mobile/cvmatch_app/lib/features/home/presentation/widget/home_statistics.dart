import 'package:flutter/material.dart';

class HomeStatistics extends StatelessWidget {
  const HomeStatistics({
    super.key,
    required this.totalAnalyses,
    required this.averageMatchScore,
    required this.cvsUploaded,
  });

  final int totalAnalyses;
  final int averageMatchScore;
  final int cvsUploaded;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _HomeStatCard(
            icon: Icons.analytics_outlined,
            label: 'Total Analyses',
            value: '$totalAnalyses',
            color: const Color(0xFF2563EB),
            iconBackground: const Color(0xFFEAF1FF),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _HomeStatCard(
            icon: Icons.track_changes_rounded,
            label: 'Average Match',
            value: '$averageMatchScore%',
            color: const Color(0xFF16845B),
            iconBackground: const Color(0xFFE8F6EF),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _HomeStatCard(
            icon: Icons.description_outlined,
            label: 'CVs Uploaded',
            value: '$cvsUploaded',
            color: const Color(0xFF805AD5),
            iconBackground: const Color(0xFFF1ECFF),
          ),
        ),
      ],
    );
  }
}

class _HomeStatCard extends StatelessWidget {
  const _HomeStatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.iconBackground,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 118),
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
            child: Icon(icon, size: 17, color: color),
          ),
          const SizedBox(height: 9),
          Text(
            value,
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
