import 'package:cloud_firestore/cloud_firestore.dart'
    show FirebaseFirestore, CollectionReference;
import 'package:flutter/cupertino.dart';
import 'package:hire_iq/models/resume_submission.dart' show ResumeSubmission;

class ResumeAnalysisService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  Future<void> insertResumeSubmission(ResumeSubmission submission) async {
    final CollectionReference submissionsCollection = _firestore.collection(
      'resumeSubmissions',
    );

    try {
      await submissionsCollection.doc(submission.id).set(submission.toMap());
      debugPrint('ResumeSubmission inserted successfully!');
    } catch (e) {
      debugPrint('Error inserting ResumeSubmission: $e');
      throw Exception(e);
    }
  }



}
