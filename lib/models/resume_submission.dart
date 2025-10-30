import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hire_iq/models/analysis_report.dart' show AnalysisReport;

class ResumeSubmission {
  final String id;
  final DocumentReference userId;
  final String jobTitle;
  final String jobDescription;
  final String? resumePublicId; // the converted image for cloudinary
  final String? resumeText;

  final AnalysisReport? analysisReport;

  final DateTime createdAt;
  final DateTime? analyzedAt;

  ResumeSubmission({
    required this.id,
    required this.userId,
    required this.jobTitle,
    required this.jobDescription,
    this.resumePublicId,
    this.resumeText,
    this.analysisReport,
    required this.createdAt,
    this.analyzedAt,
  });

  // --- FACTORY FROM SNAPSHOT (Firestore) ---
  factory ResumeSubmission.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return ResumeSubmission(
      id: snapshot.id,
      userId: data['userId'] as DocumentReference,
      jobTitle: data['jobTitle'] ?? '',
      jobDescription: data['jobDescription'] ?? '',
      resumeText: data['resumeText'] as String?,

      // MAPPING NEW FIELD: Casts the Firestore Map directly.
      analysisReport: data['analysisReport'] != null
          ? AnalysisReport.fromMap(
              data['analysisReport'] as Map<String, dynamic>,
            )
          : null,

      createdAt: (data['createdAt'] as Timestamp).toDate(),
      analyzedAt: data['analyzedAt'] != null
          ? (data['analyzedAt'] as Timestamp).toDate()
          : null,
      resumePublicId: data['resumePublicId'] as String?,
    );
  }

  // --- FACTORY FROM JSON (e.g., API response) ---
  factory ResumeSubmission.fromJson(Map<String, dynamic> json) {
    return ResumeSubmission(
      id: json['id'] as String,
      userId: json['userId'] as DocumentReference,
      jobTitle: json['jobTitle'] as String,
      jobDescription: json['jobDescription'] as String,
      resumeText: json['resumeText'] as String?,

      // MAPPING NEW FIELD
      analysisReport: json['analysisReport'] != null
          ? AnalysisReport.fromMap(
              json['analysisReport'] as Map<String, dynamic>,
            )
          : null,

      // Assuming API provides DateTime/String that is converted externally
      createdAt: json['createdAt'] as DateTime,
      analyzedAt: json['analyzedAt'] as DateTime?,
      resumePublicId: json['resumePublicId'] as String?,
    );
  }

  // --- TO MAP (for writing to Firestore) ---
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'jobTitle': jobTitle,
      'jobDescription': jobDescription,
      if (resumeText != null) 'resumeText': resumeText,

      // MAPPING NEW FIELD
      if (analysisReport != null) 'analysisReport': analysisReport!.toMap(),

      'createdAt': Timestamp.fromDate(createdAt),
      if (analyzedAt != null) 'analyzedAt': Timestamp.fromDate(analyzedAt!),
      if (resumePublicId != null) 'resumePublicId': resumePublicId,
    };
  }
}
