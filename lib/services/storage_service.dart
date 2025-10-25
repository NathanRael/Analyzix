import 'package:cloud_firestore/cloud_firestore.dart'
    show FirebaseFirestore, FieldValue, Timestamp;
import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart'
    show Fluttertoast, Toast, ToastGravity;
import 'package:hire_iq/models/app_file.dart';
import 'package:hire_iq/utils/helpers.dart';

class StorageService {
  Future<String?> uploadFileToFirebase(
    PlatformFile file,
    String storagePath,
  ) async {
    if (file.bytes == null) {
      throw Exception("File bytes are null");
    }
    try {
      final fileBytes = file.bytes!;

      final storageRef = FirebaseStorage.instance.ref().child(storagePath);

      final task = storageRef.putData(
        fileBytes,
        SettableMetadata(
          contentType: getMimeTypeFromExtension(file.extension ?? "pdf"),
        ),
      );
      final snapshot = await task;
      return snapshot.ref.getDownloadURL();
    } on FirebaseException catch (e) {
      debugPrint('Firebase Storage Error: $e');
      throw Exception(e);
    } catch (e) {
      debugPrint('Unknown Error: $e');
      throw Exception(e);
    }
  }

  Future<void> uploadUserResume(PlatformFile file, User user) async {
    try {
      final downloadUrl = await uploadFileToFirebase(
        file,
        '/user_uploads/${user.uid}/${DateTime.now().millisecondsSinceEpoch}_${file.name}',
      );

      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);

      final fileMap = AppFile.createNew(
        userRef: userRef,
        type: file.extension!,
        downloadUrl: downloadUrl,
      );

      await FirebaseFirestore.instance.collection('files').add(fileMap.toMap());
      debugPrint("Resume uploaded");
    } on FirebaseException catch (e) {
      debugPrint("Error while uploading file : ${e.message}");
      Fluttertoast.showToast(
        msg: "Upload error : ${e.message}",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Unknown error : $e",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      debugPrint("Unknown error : $e");
    }
  }
}
