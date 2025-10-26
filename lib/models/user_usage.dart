import 'package:cloud_firestore/cloud_firestore.dart';

class UserUsage {
  final String id;
  final DocumentReference userRef;
  final String date; // Format: yyyy-MM-dd
  final int analysesCount;
  final int dailyLimit;
  final Timestamp? lastUpdatedAt;

  UserUsage({
    required this.id,
    required this.userRef,
    required this.date,
    required this.analysesCount,
    required this.dailyLimit,
    this.lastUpdatedAt,
  });

  factory UserUsage.fromSnapshot(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserUsage(
      id: doc.id,
      userRef: data['userRef'] as DocumentReference,
      date: data['date'] ?? '',
      analysesCount: data['analysesCount'] ?? 0,
      dailyLimit: data['dailyLimit'] ?? 5,
      lastUpdatedAt: data['lastUpdatedAt'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userRef': userRef,
      'date': date,
      'analysesCount': analysesCount,
      'dailyLimit': dailyLimit,
      'lastUpdatedAt': lastUpdatedAt ?? FieldValue.serverTimestamp(),
    };
  }

  UserUsage copyWith({
    String? id,
    DocumentReference? userRef,
    String? date,
    int? analysesCount,
    int? dailyLimit,
    Timestamp? lastUpdatedAt,
  }) {
    return UserUsage(
      id: id ?? this.id,
      userRef: userRef ?? this.userRef,
      date: date ?? this.date,
      analysesCount: analysesCount ?? this.analysesCount,
      dailyLimit: dailyLimit ?? this.dailyLimit,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }
}
