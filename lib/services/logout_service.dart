import 'package:firebase_auth/firebase_auth.dart';

class LogoutService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> logout() async {
    await _auth.signOut();
  }
}
