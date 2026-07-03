import 'package:firebase_auth/firebase_auth.dart';

class EmailAuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<void> sendEmailLink(String email) async {
    final ActionCodeSettings settings = ActionCodeSettings(
      url: 'http://localhost:5000', // for web testing
      handleCodeInApp: true,
    );

    await _auth.sendSignInLinkToEmail(
      email: email,
      actionCodeSettings: settings,
    );
  }

  static Future<void> signInWithEmailLink(
      String email, String emailLink) async {
    if (_auth.isSignInWithEmailLink(emailLink)) {
      await _auth.signInWithEmailLink(
        email: email,
        emailLink: emailLink,
      );
    }
  }
}