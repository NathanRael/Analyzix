import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  Future<void> loginWithEmailAndPassword (String email, String password) async {
    FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);
  }
}