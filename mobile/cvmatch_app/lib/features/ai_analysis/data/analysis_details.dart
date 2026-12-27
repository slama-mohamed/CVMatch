/// The result of an analysis: just returned by the AI, or saved in the history.
class AnalysisDetails {
  const AnalysisDetails({
    required this.jobTitle,
    required this.cvFileName,
    required this.score,
    required this.matchedSkills,
    required this.missingSkills,
    required this.extraSkills,
    required this.recommendations,
    this.breakdown = const [],
    this.warnings = const [],
  });

  final String jobTitle;
  final String cvFileName;
  final int score;
  final List<AnalysisSkill> matchedSkills;
  final List<AnalysisSkill> missingSkills;
  final List<AnalysisSkill> extraSkills;
  final List<AnalysisRecommendation> recommendations;

  // Only known just after the analysis: they are not saved in the database
  final List<ScorePart> breakdown;
  final List<String> warnings;

  /// Answer of POST /api/analyses (the AI service result)
  factory AnalysisDetails.fromAiResult(Map<String, dynamic> json) {
    return AnalysisDetails(
      jobTitle: _title(json['job']?['title']),
      cvFileName: json['filename']?.toString() ?? '',
      score: _score(json['score']),
      matchedSkills: _list(json['matched_skills'], AnalysisSkill.fromJson),
      missingSkills: _list(json['missing_skills'], AnalysisSkill.fromJson),
      extraSkills: _list(json['extra_skills'], AnalysisSkill.fromJson),
      recommendations: _list(
        json['recommendations'],
        AnalysisRecommendation.fromJson,
      ),
      breakdown: _list(json['breakdown'], ScorePart.fromJson),
      warnings: _list(json['warnings'], (item) => item.toString()),
    );
  }

  /// Answer of GET /api/analyses/{id}
  factory AnalysisDetails.fromSaved(Map<String, dynamic> json) {
    return AnalysisDetails(
      jobTitle: _title(json['jobTitle']),
      cvFileName: json['cvFileName']?.toString() ?? '',
      score: _score(json['globalScore']),
      matchedSkills: _list(json['matchedSkills'], AnalysisSkill.fromJson),
      missingSkills: _list(json['missingSkills'], AnalysisSkill.fromJson),
      extraSkills: _list(json['extraSkills'], AnalysisSkill.fromJson),
      recommendations: _list(
        json['recommendations'],
        AnalysisRecommendation.fromJson,
      ),
    );
  }

  static String _title(dynamic value) {
    final title = value?.toString().trim() ?? '';
    return title.isEmpty ? 'Untitled job offer' : title;
  }

  static int _score(dynamic value) => (value as num?)?.round() ?? 0;

  static List<T> _list<T>(dynamic value, T Function(dynamic) convert) {
    return value is List ? value.map(convert).toList() : [];
  }
}

class AnalysisSkill {
  const AnalysisSkill(this.name, {this.isOptional = false});

  final String name;

  /// True when the job offer only says "nice to have"
  final bool isOptional;

  // The AI sends objects, the saved analysis sends only the names
  factory AnalysisSkill.fromJson(dynamic json) {
    if (json is Map) {
      return AnalysisSkill(
        json['name'].toString(),
        isOptional: json['importance'] == 'nice_to_have',
      );
    }
    return AnalysisSkill(json.toString());
  }
}

class AnalysisRecommendation {
  const AnalysisRecommendation({
    required this.title,
    required this.detail,
    required this.priority,
    this.source = 'rules',
  });

  final String title;
  final String detail;

  /// high, medium or low
  final String priority;

  /// "llm" when written by the AI, "rules" otherwise
  final String source;

  factory AnalysisRecommendation.fromJson(dynamic json) {
    return AnalysisRecommendation(
      title: json['title']?.toString() ?? '',
      detail: json['detail']?.toString() ?? '',
      priority: json['priority']?.toString() ?? 'medium',
      source: json['source']?.toString() ?? 'rules',
    );
  }
}

/// One line of the score calculation, for example "Experience: 50%"
class ScorePart {
  const ScorePart({
    required this.label,
    required this.score,
    required this.weight,
  });

  final String label;
  final int score;
  final int weight;

  factory ScorePart.fromJson(dynamic json) {
    return ScorePart(
      label: json['label']?.toString() ?? '',
      score: AnalysisDetails._score(json['score']),
      weight: AnalysisDetails._score(json['weight']),
    );
  }
}
