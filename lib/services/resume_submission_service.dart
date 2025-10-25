import 'package:cloud_firestore/cloud_firestore.dart'
    show FirebaseFirestore, CollectionReference;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hire_iq/models/resume_submission.dart';

class ResumeSubmissionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _collectionName = "resumeSubmissions";

  Future<List<ResumeSubmission>> getUserResumeSubmissions(String userId) async {
    final userRef = _firestore.doc("users/$userId");

    final querySnapshot = await _firestore
        .collection(_collectionName)
        .where("userId", isEqualTo: userRef)
        .orderBy('createdAt', descending: true)
        .get();

    return querySnapshot.docs
        .map((doc) => ResumeSubmission.fromSnapshot(doc))
        .toList();
  }

  Future<void> insertResumeSubmission(ResumeSubmission submission) async {
    final CollectionReference submissionsCollection = _firestore.collection(
      _collectionName,
    );

    try {
      await submissionsCollection.doc(submission.id).set(submission.toMap());
      debugPrint('ResumeSubmission inserted successfully!');
    } catch (e) {
      debugPrint('Error inserting ResumeSubmission: $e');
      throw Exception(e);
    }
  }

  Future<ResumeSubmission> getUserResumeSubmission(
    String userId,
    String resumeSubmissionId,
  ) async {
    final docRef = _firestore
        .collection(_collectionName)
        .doc(resumeSubmissionId);
    final docSnapshot = await docRef.get();

    if (!docSnapshot.exists) {
      throw Exception(
        "ResumeSubmission with ID $resumeSubmissionId not found.",
      );
    }

    final data = docSnapshot.data();

    final userRef = _firestore.doc("users/$userId");
    if (data!['userId'] != userRef) {
      throw Exception("Access denied: Submission does not belong to the user.");
    }

    return ResumeSubmission.fromSnapshot(docSnapshot);
  }
}
