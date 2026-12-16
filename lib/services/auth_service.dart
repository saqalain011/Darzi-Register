import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Why an auth or Drive operation failed. The UI maps these to ARB strings so
/// the user always sees a clear reason instead of a crash.
enum AuthFailureReason {
  cancelled,
  noInternet,
  signInNotEnabled,
  configMissing,
  requiresRecentLogin,
  driveAccessDenied,
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.reason, [this.cause]);

  final AuthFailureReason reason;
  final Object? cause;

  @override
  String toString() => 'AuthFailure($reason): $cause';
}

/// Firebase Auth + Google Sign-In, with an offline-friendly cached session.
///
/// The Firebase user is persisted on device by the SDK, so after the first
/// successful sign-in the app opens without internet. Google Drive access is
/// requested lazily and its access token is short-lived; the backup service
/// asks for one for each run.
class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  /// Only this scope is ever requested. The backup lives in the user's own
  /// hidden app data folder; shop, customer and order data never leave the
  /// phone except through that backup.
  static const String driveAppDataScope =
      'https://www.googleapis.com/auth/drive.appdata';

  static const String _ownerUidKey = 'auth.owner_uid';

  bool _firebaseReady = false;
  Object? _startupError;
  bool _googleReady = false;
  Future<void>? _googleInit;

  /// True when [initialize] managed to start Firebase.
  bool get isFirebaseReady => _firebaseReady;

  /// Non-null when Firebase could not start (for example a missing config).
  Object? get startupError => _startupError;

  /// Called from main() before runApp. Never waits on the network itself.
  Future<void> initialize() async {
    if (_firebaseReady) return;
    try {
      if (Firebase.apps.isEmpty) {
        // Local file read; the timeout only guards against a wedged platform
        // channel so the splash can never hang on startup.
        await Firebase.initializeApp().timeout(const Duration(seconds: 5));
      }
      _firebaseReady = true;
      _startupError = null;
    } catch (error) {
      _startupError = error;
      debugPrint('Firebase initialize failed: $error');
    }
  }

  /// The signed-in Firebase user, or null. Safe before Firebase is ready.
  User? get currentUser {
    if (!_firebaseReady) return null;
    try {
      return FirebaseAuth.instance.currentUser;
    } catch (error) {
      debugPrint('Could not read Firebase user: $error');
      return null;
    }
  }

  /// Emits whenever the Firebase session changes (sign in, sign out, token).
  Stream<User?> get authStateChanges {
    if (!_firebaseReady) return const Stream<User?>.empty();
    try {
      return FirebaseAuth.instance.authStateChanges();
    } catch (error) {
      debugPrint('Could not watch Firebase auth state: $error');
      return const Stream<User?>.empty();
    }
  }

  String get email => currentUser?.email ?? '';

  Future<String?> ownerUid() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString(_ownerUidKey);
  }

  /// Remembers which Google account owns the local data on this phone.
  Future<void> rememberOwner(String uid) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ownerUidKey, uid);
  }

  Future<void> forgetOwner() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove(_ownerUidKey);
  }

  Future<void> _ensureGoogleInitialized() {
    _googleInit ??= _initializeGoogle();
    return _googleInit!;
  }

  Future<void> _initializeGoogle() async {
    if (_googleReady) return;
    // With google-services.json on Android no client id is needed here.
    await GoogleSignIn.instance.initialize();
    _googleReady = true;
  }

  /// Interactive Google sign-in followed by Firebase Auth.
  ///
  /// Throws [AuthFailure] with a reason the Login screen can show.
  Future<User> signInWithGoogle() async {
    if (!_firebaseReady) {
      throw const AuthFailure(AuthFailureReason.configMissing);
    }

    final GoogleSignInAccount account;
    try {
      await _ensureGoogleInitialized();
      account = await GoogleSignIn.instance.authenticate(
        scopeHint: const <String>[driveAppDataScope],
      );
    } on GoogleSignInException catch (error) {
      throw AuthFailure(_mapGoogleError(error), error);
    } on Object catch (error) {
      throw AuthFailure(_mapNetworkError(error), error);
    }

    final String? idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const AuthFailure(AuthFailureReason.configMissing);
    }

    final User user;
    try {
      final UserCredential credential = await FirebaseAuth.instance
          .signInWithCredential(
            GoogleAuthProvider.credential(idToken: idToken),
          );
      final User? signedIn = credential.user;
      if (signedIn == null) {
        throw const AuthFailure(AuthFailureReason.unknown);
      }
      user = signedIn;
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_mapFirebaseError(error), error);
    } on Object catch (error) {
      throw AuthFailure(_mapNetworkError(error), error);
    }

    // Best effort: ask for Drive now so the first backup is less likely to
    // interrupt. A refusal is not fatal; backup retries and reports later.
    try {
      await account.authorizationClient.authorizeScopes(
        const <String>[driveAppDataScope],
      );
    } on Object catch (error) {
      debugPrint('Drive scope not granted at sign-in: $error');
    }

    return user;
  }

  /// Access token for the Drive app data folder, or null when unavailable
  /// without user interaction.
  ///
  /// With [prompt] the Google account chooser/consent may be shown.
  Future<String?> driveAccessToken({bool prompt = false}) async {
    await _ensureGoogleInitialized();

    GoogleSignInAccount? account;
    try {
      account = await GoogleSignIn.instance.attemptLightweightAuthentication();
    } on Object catch (error) {
      debugPrint('Silent Google sign-in failed: $error');
    }

    final GoogleSignInAuthorizationClient client =
        account?.authorizationClient ??
        GoogleSignIn.instance.authorizationClient;
    try {
      final GoogleSignInClientAuthorization? silent = await client
          .authorizationForScopes(const <String>[driveAppDataScope]);
      if (silent != null) return silent.accessToken;
      if (!prompt) return null;
      final GoogleSignInClientAuthorization authorization = await client
          .authorizeScopes(const <String>[driveAppDataScope]);
      return authorization.accessToken;
    } on GoogleSignInException catch (error) {
      throw AuthFailure(_mapGoogleError(error), error);
    } on Object catch (error) {
      throw AuthFailure(_mapNetworkError(error), error);
    }
  }

  /// Deletes the Firebase user.
  ///
  /// The Drive backup is removed by [BackupService] and local data by the
  /// caller. Throws [AuthFailure] without touching local data when it fails.
  Future<void> deleteAccount() async {
    final User? user = currentUser;
    if (user == null) {
      throw const AuthFailure(AuthFailureReason.unknown);
    }

    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      throw AuthFailure(_mapFirebaseError(error), error);
    } on Object catch (error) {
      throw AuthFailure(_mapNetworkError(error), error);
    }

    await signOut();
  }

  Future<void> signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } on Object catch (error) {
      debugPrint('Firebase sign-out failed: $error');
    }
    try {
      await _ensureGoogleInitialized();
      await GoogleSignIn.instance.signOut();
    } on Object catch (error) {
      debugPrint('Google sign-out failed: $error');
    }
  }

  AuthFailureReason _mapGoogleError(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
      case GoogleSignInExceptionCode.interrupted:
        return AuthFailureReason.cancelled;
      case GoogleSignInExceptionCode.clientConfigurationError:
        return AuthFailureReason.configMissing;
      case GoogleSignInExceptionCode.providerConfigurationError:
        return AuthFailureReason.signInNotEnabled;
      case GoogleSignInExceptionCode.userMismatch:
        return AuthFailureReason.unknown;
      case GoogleSignInExceptionCode.uiUnavailable:
        return AuthFailureReason.unknown;
      case GoogleSignInExceptionCode.unknownError:
        return _mapNetworkError(error);
    }
  }

  AuthFailureReason _mapFirebaseError(FirebaseAuthException error) {
    switch (error.code) {
      case 'network-request-failed':
        return AuthFailureReason.noInternet;
      case 'operation-not-allowed':
      case 'admin-restricted-operation':
        return AuthFailureReason.signInNotEnabled;
      case 'requires-recent-login':
        return AuthFailureReason.requiresRecentLogin;
      case 'invalid-credential':
      case 'account-exists-with-different-credential':
      case 'credential-already-in-use':
      case 'internal-error':
        return AuthFailureReason.configMissing;
      default:
        return _mapNetworkError(error);
    }
  }

  AuthFailureReason _mapNetworkError(Object error) {
    final String text = error.toString().toLowerCase();
    if (text.contains('network') ||
        text.contains('socket') ||
        text.contains('offline') ||
        text.contains('unavailable') ||
        text.contains('connection')) {
      return AuthFailureReason.noInternet;
    }
    return AuthFailureReason.unknown;
  }
}
