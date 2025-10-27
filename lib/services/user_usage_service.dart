import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hire_iq/services/config_service.dart';
import 'package:intl/intl.dart';

import '../models/user_usage.dart';

class UserUsageService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _collectionName = "userUsages";

  Future<UserUsage> getOrCreateUserUsage(DocumentReference userRef) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final id = "${userRef.id}_$today";
    final docRef = _firestore.collection(_collectionName).doc(id);

    final snapshot = await docRef.get();

    if (snapshot.exists) {
      return UserUsage.fromSnapshot(snapshot);
    } else {
      final configService = ConfigService();
      final newUsage = UserUsage(
        id: id,
        userRef: userRef,
        date: today,
        analysesCount: 0,
        dailyLimit: configService.dailyLimit,
        lastUpdatedAt: Timestamp.now(),
      );
      await docRef.set(newUsage.toMap());
      return newUsage;
    }
  }

  static Future<void> incrementActiveUserAnalyses() async {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final docRef = FirebaseFirestore.instance.collection('users').doc(userId);
    final userUsageService = UserUsageService();
    await userUsageService.incrementAnalyses(docRef);
  }


  Future<void> incrementAnalyses(DocumentReference userRef) async {
    final usage = await getOrCreateUserUsage(userRef);

    if (usage.analysesCount >= usage.dailyLimit) {
      throw Exception("Daily analysis limit reached");
    }

    final id = "${userRef.id}_${usage.date}";
    final docRef = _firestore.collection(_collectionName).doc(id);

    await docRef.update({
      'analysesCount': FieldValue.increment(1),
      'lastUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> resetAllUsages() async {
    final snapshot = await _firestore.collection(_collectionName).get();
    for (final doc in snapshot.docs) {
      await doc.reference.update({'analysesCount': 0});
    }
  }
}


void handleDailyLimitReached(UserUsage userUsage)  {
  final hasReachedDailyLimit = userUsage.analysesCount >= userUsage.dailyLimit;
  if (hasReachedDailyLimit) {
    Fluttertoast.showToast(
      msg: "Unable to analyze resume :  Daily analysis limit reached",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
    throw Exception("Daily analysis limit reached");
  }
}