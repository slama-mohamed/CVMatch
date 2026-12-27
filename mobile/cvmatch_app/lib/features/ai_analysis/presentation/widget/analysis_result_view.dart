import 'package:cvmatch_app/features/ai_analysis/data/analysis_details.dart';
import 'package:cvmatch_app/features/history/presentation/widget/analysis_history_card.dart';
import 'package:flutter/material.dart';

const Color _darkText = Color(0xFF172033);
const Color _mutedText = Color(0xFF64748B);
const Color _blue = Color(0xFF2563EB);
const Color _green = Color(0xFF16845B);
const Color _greenBackground = Color(0xFFE8F6EF);
const Color _red = Color(0xFFB54747);
const Color _redBackground = Color(0xFFFFEEEE);
const Color _amber = Color(0xFF946010);
const Color _amberBackground = Color(0xFFFFF5E5);
const Color _greyBackground = Color(0xFFEEF1F5);

/// Score, skills and recommendations of an analysis
class AnalysisResultView extends StatelessWidget {
  const AnalysisResultView({super.key, required this.details});

  final AnalysisDetails details;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            _ScoreCard(details: details),
            if (details.warnings.isNotEmpty)
              _Section(
                title: 'Please note',
                child: Text(
                  details.warnings.join('\n'),
                  style: const TextStyle(color: _amber, height: 1.4),
                ),
              ),
            if (details.breakdown.isNotEmpty)
              _Section(
                title: 'How the score is calculated',
                child: Column(
                  children: [
                    for (final part in details.breakdown) _ScoreBar(part: part),
                  ],
                ),
              ),
            _Section(
              title: 'Matched skills (${details.matchedSkills.length})',
              child: _SkillChips(
                skills: details.matchedSkills,
                emptyText: 'No skill of the job offer was found in your CV.',
                icon: Icons.check_rounded,
                color: _green,
                background: _greenBackground,
              ),
            ),
            _Section(
              title: 'Missing skills (${details.missingSkills.length})',
              child: _SkillChips(
                skills: details.missingSkills,
                emptyText: 'No missing skill was found.',
                icon: Icons.close_rounded,
                color: _red,
                background: _redBackground,
              ),
            ),
            if (details.extraSkills.isNotEmpty)
              _Section(
                title:
                    'Other skills in your CV (${details.extraSkills.length})',
                child: _SkillChips(
                  skills: details.extraSkills,
                  emptyText: '',
                  icon: Icons.add_rounded,
                  color: _mutedText,
                  background: _greyBackground,
                ),
              ),
            if (details.recommendations.isNotEmpty) ...[
              const SizedBox(height: 24),
              const Text(
                'Recommendations',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: _darkText,
                ),
              ),
              for (final recommendation in details.recommendations)
                _RecommendationCard(recommendation: recommendation),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.details});

  final AnalysisDetails details;

  @override
  Widget build(BuildContext context) {
    final status = AnalysisMatchStatus.fromScore(details.score);
    final found = details.matchedSkills.length;
    final total = found + details.missingSkills.length;

    return _Card(
      child: Column(
        children: [
          SizedBox(
            width: 132,
            height: 132,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: details.score.clamp(0, 100) / 100,
                  strokeWidth: 10,
                  strokeCap: StrokeCap.round,
                  backgroundColor: const Color(0xFFE9EDF4),
                  color: status.color,
                ),
                Center(
                  child: Text(
                    '${details.score}%',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: _darkText,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _Badge(
            label: status.label,
            color: status.color,
            background: status.background,
          ),
          const SizedBox(height: 14),
          Text(
            details.jobTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: _darkText,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            details.cvFileName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, color: _mutedText),
          ),
          if (total > 0) ...[
            const SizedBox(height: 12),
            Text(
              '$found of $total skills found in your CV',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: _darkText),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScoreBar extends StatelessWidget {
  const _ScoreBar({required this.part});

  final ScorePart part;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  part.label,
                  style: const TextStyle(fontSize: 13, color: _darkText),
                ),
              ),
              Text(
                '${part.score}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: _darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: part.score.clamp(0, 100) / 100,
            minHeight: 7,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: const Color(0xFFE9EDF4),
            color: _blue,
          ),
          const SizedBox(height: 4),
          Text(
            'Counts for ${part.weight}% of the score',
            style: const TextStyle(fontSize: 11, color: _mutedText),
          ),
        ],
      ),
    );
  }
}

class _SkillChips extends StatelessWidget {
  const _SkillChips({
    required this.skills,
    required this.emptyText,
    required this.icon,
    required this.color,
    required this.background,
  });

  final List<AnalysisSkill> skills;
  final String emptyText;
  final IconData icon;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    if (skills.isEmpty) {
      return Text(emptyText, style: const TextStyle(color: _mutedText));
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final skill in skills)
          _Badge(
            label: skill.isOptional ? '${skill.name} (optional)' : skill.name,
            icon: icon,
            color: color,
            background: background,
          ),
      ],
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  const _RecommendationCard({required this.recommendation});

  final AnalysisRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    final (label, color, background) = switch (recommendation.priority) {
      'high' => ('High priority', _red, _redBackground),
      'low' => ('Low priority', _mutedText, _greyBackground),
      _ => ('Medium priority', _amber, _amberBackground),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _Badge(label: label, color: color, background: background),
                if (recommendation.source == 'llm')
                  const _Badge(
                    label: 'AI suggestion',
                    color: _blue,
                    background: Color(0xFFEAF1FE),
                    icon: Icons.auto_awesome,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              recommendation.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            if (recommendation.detail.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                recommendation.detail,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: _mutedText,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: _darkText,
              ),
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE9EDF4)),
      ),
      child: child,
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.color,
    required this.background,
    this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: color),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
