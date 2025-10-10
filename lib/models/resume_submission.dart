import 'package:cloud_firestore/cloud_firestore.dart';

class ResumeSubmission {
  final String id;
  final DocumentReference userId;
  final String jobTitle;
  final String jobDescription;
  final int? yearsOfExperience;
  final String? resumeUrl;
  final String? resumeText;
  final double? matchRate;
  final String? verdict;
  final List<String>? matchedKeywords;
  final List<String>? missingKeywords;
  final List<String>? suggestions;
  final DateTime createdAt;
  final DateTime? analyzedAt;

  ResumeSubmission({
    required this.id,
    required this.userId,
    required this.jobTitle,
    required this.jobDescription,
    this.yearsOfExperience,
    this.resumeUrl,
    this.resumeText,
    this.matchRate,
    this.verdict,
    this.matchedKeywords,
    this.missingKeywords,
    this.suggestions,
    required this.createdAt,
    this.analyzedAt,
  });

  factory ResumeSubmission.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return ResumeSubmission(
      id: snapshot.id,
      userId: data['userId'],
      jobTitle: data['jobTitle'] ?? '',
      jobDescription: data['jobDescription'] ?? '',
      yearsOfExperience: data['yearsOfExperience'],
      resumeUrl: data['resumeUrl'],
      resumeText: data['resumeText'],
      matchRate: (data['matchRate'] as num?)?.toDouble(),
      verdict: data['verdict'],
      matchedKeywords: (data['matchedKeywords'] as List<dynamic>?)?.cast<String>(),
      missingKeywords: (data['missingKeywords'] as List<dynamic>?)?.cast<String>(),
      suggestions: (data['suggestions'] as List<dynamic>?)?.cast<String>(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      analyzedAt: data['analyzedAt'] != null ? (data['analyzedAt'] as Timestamp).toDate() : null,
    );
  }

  factory ResumeSubmission.fromJson(Map<String, dynamic> json) {
    return ResumeSubmission(
      id: json['id'],
      userId: json['userId'],
      jobTitle: json['jobTitle'],
      jobDescription: json['jobDescription'],
      yearsOfExperience: json['yearsOfExperience'],
      resumeUrl: json['resumeUrl'],
      resumeText: json['resumeText'],
      matchRate: (json['matchRate'] as num?)?.toDouble(),
      verdict: json['verdict'],
      matchedKeywords: (json['matchedKeywords'] as List<dynamic>?)?.cast<String>(),
      missingKeywords: (json['missingKeywords'] as List<dynamic>?)?.cast<String>(),
      suggestions: (json['suggestions'] as List<dynamic>?)?.cast<String>(),
      createdAt: json['createdAt'],
      analyzedAt: json['analyzedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'jobTitle': jobTitle,
      'jobDescription': jobDescription,
      if (yearsOfExperience != null) 'yearsOfExperience': yearsOfExperience,
      if (resumeUrl != null) 'resumeUrl': resumeUrl,
      if (resumeText != null) 'resumeText': resumeText,
      if (matchRate != null) 'matchRate': matchRate,
      if (verdict != null) 'verdict': verdict,
      if (matchedKeywords != null) 'matchedKeywords': matchedKeywords,
      if (missingKeywords != null) 'missingKeywords': missingKeywords,
      if (suggestions != null) 'suggestions': suggestions,
      'createdAt': Timestamp.fromDate(createdAt),
      if (analyzedAt != null) 'analyzedAt': Timestamp.fromDate(analyzedAt!),
    };
  }
}
