// The main class to hold the entire AI feedback structure.
class AnalysisReport {
  final int overallScore;
  final String matchSummary;
  final Map<String, SectionAnalysis> sections;
  final KeywordsAnalysis keywords;
  final List<String> suggestions;
  final AtsCompatibility atsCompatibility;

  AnalysisReport({
    required this.overallScore,
    required this.matchSummary,
    required this.sections,
    required this.keywords,
    required this.suggestions,
    required this.atsCompatibility,
  });

  // Factory constructor to create an instance from a map (e.g., from Firestore)
  factory AnalysisReport.fromMap(Map<String, dynamic> map) {
    return AnalysisReport(
      overallScore: map['overall_score'] as int,
      matchSummary: map['match_summary'] as String,
      sections: (map['sections'] as Map<String, dynamic>).map(
            (key, value) => MapEntry(key, SectionAnalysis.fromMap(value as Map<String, dynamic>)),
      ),
      keywords: KeywordsAnalysis.fromMap(map['keywords'] as Map<String, dynamic>),
      suggestions: (map['suggestions'] as List<dynamic>).cast<String>(),
      atsCompatibility: AtsCompatibility.fromMap(map['ats_compatibility'] as Map<String, dynamic>),
    );
  }

  // Method to convert the instance to a map (e.g., for writing to Firestore)
  Map<String, dynamic> toMap() {
    return {
      'overall_score': overallScore,
      'match_summary': matchSummary,
      'sections': sections.map((key, value) => MapEntry(key, value.toMap())),
      'keywords': keywords.toMap(),
      'suggestions': suggestions,
      'ats_compatibility': atsCompatibility.toMap(),
    };
  }
}

// -----------------------------------------------------------------------------

// Class for the individual section analysis (e.g., 'technical_skills', 'experience')
class SectionAnalysis {
  final int score;
  final String feedback;
  final List<String>? matched; // Only for skills/keywords sections
  final List<String>? missing; // Only for skills/keywords sections

  SectionAnalysis({
    required this.score,
    required this.feedback,
    this.matched,
    this.missing,
  });

  factory SectionAnalysis.fromMap(Map<String, dynamic> map) {
    return SectionAnalysis(
      score: map['score'] as int,
      feedback: map['feedback'] as String,
      matched: (map['matched'] as List<dynamic>?)?.cast<String>(),
      missing: (map['missing'] as List<dynamic>?)?.cast<String>(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'score': score,
      'feedback': feedback,
      if (matched != null) 'matched': matched,
      if (missing != null) 'missing': missing,
    };
  }
}

// -----------------------------------------------------------------------------

// Class for the overall keyword match data
class KeywordsAnalysis {
  final List<String> matched;
  final List<String> missing;

  KeywordsAnalysis({
    required this.matched,
    required this.missing,
  });

  factory KeywordsAnalysis.fromMap(Map<String, dynamic> map) {
    return KeywordsAnalysis(
      matched: (map['matched'] as List<dynamic>).cast<String>(),
      missing: (map['missing'] as List<dynamic>).cast<String>(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'matched': matched,
      'missing': missing,
    };
  }
}

// -----------------------------------------------------------------------------

// Class for the ATS compatibility check data
class AtsCompatibility {
  final int score;
  final List<String> issues;

  AtsCompatibility({
    required this.score,
    required this.issues,
  });

  factory AtsCompatibility.fromMap(Map<String, dynamic> map) {
    return AtsCompatibility(
      score: map['score'] as int,
      issues: (map['issues'] as List<dynamic>).cast<String>(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'score': score,
      'issues': issues,
    };
  }
}