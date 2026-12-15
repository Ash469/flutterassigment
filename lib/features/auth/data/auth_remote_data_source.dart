import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/errors/app_exception.dart';
import '../domain/app_user.dart';

abstract interface class AuthRemoteDataSource {
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;
  Future<AppUser> signInWithGoogle();
  Future<void> signOut();
}

class FirebaseAuthRemoteDataSource implements AuthRemoteDataSource {
  FirebaseAuthRemoteDataSource({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
  })  : _firebaseAuth = firebaseAuth,
        _googleSignIn = googleSignIn;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;

  @override
  Stream<AppUser?> authStateChanges() {
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  @override
  AppUser? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Future<AppUser> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw const AppException(
          'Google sign-in was cancelled.',
          code: 'sign_in_cancelled',
        );
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        throw const AppException(
          'Unable to retrieve Google authentication credentials.',
          code: 'missing_google_tokens',
        );
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential =
          await _firebaseAuth.signInWithCredential(credential);

      final AppUser? appUser = _mapUser(userCredential.user);
      if (appUser == null) {
        throw const AppException(
          'Authentication succeeded, but user profile was unavailable.',
          code: 'null_user',
        );
      }
      return appUser;
    } on AppException {
      rethrow;
    } on FirebaseAuthException catch (e) {
      throw AppException(
        _mapFirebaseError(e),
        code: e.code,
        cause: e,
      );
    } catch (e) {
      throw AppException(
        'Google sign-in failed. Please check your network and Google configuration.',
        code: 'google_sign_in_failed',
        cause: e,
      );
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {
      // Ignore GoogleSignIn signOut errors and still sign out FirebaseAuth.
    }
    await _firebaseAuth.signOut();
  }

  AppUser? _mapUser(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final displayName = (user.displayName?.trim().isNotEmpty ?? false)
        ? user.displayName!.trim()
        : (email.isNotEmpty ? email.split('@').first : 'Device Owner');

    return AppUser(
      uid: user.uid,
      displayName: displayName,
      email: email,
      photoUrl: user.photoURL,
    );
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return 'Network error during sign-in. Check your internet connection.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method.';
      case 'user-disabled':
        return 'This Google account has been disabled.';
      case 'invalid-credential':
        return 'Invalid Google credentials. Please try again.';
      default:
        return e.message ?? 'Firebase authentication failed.';
    }
  }
}
