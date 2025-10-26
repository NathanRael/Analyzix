import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hire_iq/models/user.dart' as UserMap;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static final _googleSignIn = GoogleSignIn.instance;
  static bool isInitialized = false;

  static Future<void> initSignIn() async {
    if (!isInitialized) {
      _googleSignIn.initialize(
        serverClientId:
            "70915927229-enqcv1tjjiks09fqogi70b7s02qondkc.apps.googleusercontent.com",
      );
    }
    isInitialized = true;
  }

  Future<User?> signInWithGoogle() async {
    await initSignIn();
    try {
      final googleUser = await _googleSignIn.authenticate();
      final googleAuth = googleUser.authentication;
      final authClient = googleUser.authorizationClient;
      GoogleSignInClientAuthorization? authorization = await authClient
          .authorizationForScopes(['email', 'profile']);
      final accessToken = authorization?.accessToken;

      if (accessToken == null) {
        authorization = await authClient.authorizationForScopes([
          'email',
          'profile',
        ]);
        if (authorization?.accessToken == null) {
          throw FirebaseAuthException(
            code: "error",
            message: "No access token",
          );
        }
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user != null) {
        final userMap = UserMap.User(
          id: "",
          email: user.email!,
          name: user.displayName!,
          createdAt: Timestamp.now(),
        );
        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userMap.toNewUserMap());
      }
      return user;
    } catch (e) {
      debugPrint('Sign-in error: $e');
      return null;
    }
  }

  Future<User?> registerWithEmailPassword(
    String email,
    String password,
    String name,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = result.user;
      debugPrint("User UID: ${user?.uid}");

      if (user != null) {
        try {
          final userMap = UserMap.User(
            id: "",
            email: email,
            name: name,
            createdAt: Timestamp.now(),
          );

          await _firestore
              .collection('users')
              .doc(user.uid)
              .set(userMap.toNewUserMap());
          debugPrint("User data saved to Firestore");
        } catch (e) {
          debugPrint("Error saving user data to Firestore: $e");
        }
      } else {
        debugPrint("User is null, cannot save data");
      }

      return result.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('Error: $e');
      return null;
    }
  }

  Future<User?> signInWithEmailPassword(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      debugPrint('Login result ${result.user}');
      return result.user;
    } on FirebaseAuthException catch (e) {
      debugPrint('Error: $e');
      Fluttertoast.showToast(
        msg: e.message ?? "Invalid credential",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        backgroundColor: Colors.red,
        textColor: Colors.white,
        fontSize: 16.0,
      );
      return null;
    }
  }

  Future<UserMap.User?> getActiveUser() async {
    final user = _auth.currentUser;
    final docSnapshot = await _firestore
        .collection("users")
        .doc(user!.uid)
        .get();
    return UserMap.User.fromSnapshot(docSnapshot);
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Error signing out with Google: $e');
    }
    await _auth.signOut();
  }
}
