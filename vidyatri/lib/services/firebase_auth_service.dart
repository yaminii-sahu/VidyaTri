import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthResult {
  final User user;
  final String idToken;

  const FirebaseAuthResult({
    required this.user,
    required this.idToken,
  });
}

class FirebaseAuthService {
  FirebaseAuthService._();

  static bool _initialized = false;

  // Optional compile-time Firebase configuration via --dart-define for Web/Desktop/CI.
  static const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const String _appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String _messagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const String _authDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
  );
  static const String _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );

  static bool get hasCompileTimeOptions =>
      _apiKey.isNotEmpty &&
      _appId.isNotEmpty &&
      _messagingSenderId.isNotEmpty &&
      _projectId.isNotEmpty;

  static bool get isInitialized => _initialized && Firebase.apps.isNotEmpty;

  static Future<bool> initializeIfConfigured() async {
    if (Firebase.apps.isNotEmpty) {
      _initialized = true;
      return true;
    }

    try {
      if (hasCompileTimeOptions) {
        await Firebase.initializeApp(
          options: FirebaseOptions(
            apiKey: _apiKey,
            appId: _appId,
            messagingSenderId: _messagingSenderId,
            projectId: _projectId,
            authDomain: _authDomain.isNotEmpty
                ? _authDomain
                : '$_projectId.firebaseapp.com',
            storageBucket: _storageBucket.isNotEmpty ? _storageBucket : null,
          ),
        );
        _initialized = true;
        return true;
      }

      if (kIsWeb) {
        // On Web, FirebaseOptions must be supplied (via --dart-define or firebase_options.dart).
        return false;
      }

      // On Android/iOS, Firebase.initializeApp() reads google-services.json / GoogleService-Info.plist.
      await Firebase.initializeApp();
      _initialized = true;
      return true;
    } catch (_) {
      _initialized = false;
      return false;
    }
  }

  static User? get currentUser {
    if (!isInitialized) return null;
    return FirebaseAuth.instance.currentUser;
  }

  static Future<FirebaseAuthResult?> restoreSession() async {
    if (!isInitialized) return null;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) return null;
    return FirebaseAuthResult(user: user, idToken: idToken);
  }

  static Future<FirebaseAuthResult?> signInWithGoogle() async {
    if (!isInitialized) {
      throw FirebaseAuthException(
        code: 'firebase-not-configured',
        message:
            'Firebase is not configured. Add google-services.json for Android or pass FIREBASE_* --dart-define options for Web.',
      );
    }

    UserCredential credential;
    if (kIsWeb) {
      final provider = GoogleAuthProvider()
        ..addScope('email')
        ..addScope('profile')
        ..setCustomParameters({'prompt': 'select_account'});
      credential = await FirebaseAuth.instance.signInWithPopup(provider);
    } else {
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        return null; // User cancelled account selection.
      }
      final googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        throw FirebaseAuthException(
          code: 'missing-google-token',
          message: 'Google Sign-In did not return an authentication token.',
        );
      }
      final oauthCredential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      credential = await FirebaseAuth.instance.signInWithCredential(
        oauthCredential,
      );
    }

    final user = credential.user;
    if (user == null) return null;
    final idToken = await user.getIdToken(true);
    if (idToken == null || idToken.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-id-token',
        message: 'Failed to retrieve Firebase ID token.',
      );
    }
    return FirebaseAuthResult(user: user, idToken: idToken);
  }

  static Future<FirebaseAuthResult?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    if (!isInitialized) return null;
    final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) return null;
    final idToken = await user.getIdToken();
    if (idToken == null || idToken.isEmpty) return null;
    return FirebaseAuthResult(user: user, idToken: idToken);
  }

  static Future<FirebaseAuthResult?> registerWithEmailPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    if (!isInitialized) return null;
    final credential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
    final user = credential.user;
    if (user == null) return null;
    if (displayName != null && displayName.trim().isNotEmpty) {
      await user.updateDisplayName(displayName.trim());
    }
    final idToken = await user.getIdToken(true);
    if (idToken == null || idToken.isEmpty) return null;
    return FirebaseAuthResult(user: user, idToken: idToken);
  }

  static Future<bool> sendPasswordResetEmail(String email) async {
    if (!isInitialized) return false;
    await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
    return true;
  }

  static Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await GoogleSignIn().signOut();
      }
    } catch (_) {}
    try {
      if (isInitialized) {
        await FirebaseAuth.instance.signOut();
      }
    } catch (_) {}
  }

  static String mapAuthError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'firebase-not-configured':
          return error.message ?? 'Firebase Authentication is not configured.';
        case 'user-not-found':
          return 'No account found with this email address.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password. Please try again.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password is too weak. Use at least 6 characters.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'user-disabled':
          return 'This account has been disabled.';
        case 'too-many-requests':
          return 'Too many attempts. Please wait a moment and try again.';
        case 'network-request-failed':
          return 'Network error. Check your internet connection.';
        case 'popup-closed-by-user':
          return 'Google sign-in was cancelled.';
        case 'popup-blocked':
          return 'Sign-in popup was blocked by the browser. Please allow popups and try again.';
        default:
          return error.message ?? 'Authentication failed (${error.code}).';
      }
    }
    return error.toString();
  }
}
