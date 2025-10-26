import 'package:cloud_firestore/cloud_firestore.dart';

class AppFile {
  String id;
  DocumentReference userId;
  String type;
  String? downloadUrl;
  Timestamp createdAt;

  AppFile({
    required this.id,
    required this.userId,
    required this.type,
    required this.downloadUrl,
    required this.createdAt,
  });

  factory AppFile.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;

    return AppFile(
      id: snapshot.id,
      userId: data['userId'] ?? '',
      type: data['type'] ?? "",
      downloadUrl: data["downloadUrl"] ?? "",
      createdAt: data['createdAt'],
    );
  }

  factory AppFile.fromJson(Map<String, dynamic> json) {
    return AppFile(
      id: json['uid'],
      userId: json['userId'],
      type: json['type'],
      downloadUrl: json['downloadUrl'],
      createdAt: json['createdAt'],
    );
  }

  factory AppFile.createNew({
    required DocumentReference userRef,
    required String type,
    required String? downloadUrl,
  }) {
    return AppFile(
      id: '',
      userId: userRef,
      type: type,
      downloadUrl: downloadUrl,
      createdAt: Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "userId": userId,
      "type": type,
      "downloadUrl": downloadUrl,
      "createdAt": createdAt,
    };
  }
}
