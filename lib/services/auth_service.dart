/// Placeholder auth service.
///
/// TODO: connect Google sign-in / Firebase Auth when login is built.
/// These methods intentionally do not contact any backend yet.
class AuthService {
  const AuthService._();

  static Future<void> signOut() async {
    // TODO: call FirebaseAuth.instance.signOut() / GoogleSignIn.signOut().
    return;
  }

  static Future<void> deleteAccount() async {
    // TODO: call the real account deletion API once login exists.
    return;
  }
}
