import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Wraps every Firebase Auth operation.
/// All methods return an [AuthResult] so the UI never catches raw exceptions.
class AuthService {
  static final _auth = FirebaseAuth.instance;
  static final _db   = FirebaseFirestore.instance;

  // ── Current user helpers ────────────────────────────────────
  static User? get currentUser => _auth.currentUser;
  static String? get uid       => _auth.currentUser?.uid;
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Email / Password Sign Up ────────────────────────────────
  static Future<AuthResult> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String phone,
    required String role, // 'patient' or 'caregiver'
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user!.updateDisplayName(name.trim());

      // Save user profile to Firestore
      await _db.collection('users').doc(cred.user!.uid).set({
        'uid':       cred.user!.uid,
        'name':      name.trim(),
        'email':     email.trim(),
        'phone':     phone.trim(),
        'role':      role,           // 'patient' | 'caregiver'
        'language':  'en',
        'smsEnabled': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return AuthResult.success(cred.user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_friendlyError(e.code));
    } catch (e) {
      return AuthResult.failure('Unexpected error. Please try again.');
    }
  }

  // ── Email / Password Sign In ────────────────────────────────
  static Future<AuthResult> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return AuthResult.success(cred.user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_friendlyError(e.code));
    } catch (e) {
      return AuthResult.failure('Unexpected error. Please try again.');
    }
  }

  // ── Phone Number Auth (OTP) ─────────────────────────────────
  static Future<void> sendPhoneOTP({
    required String phoneNumber,  // e.g. +923001234567
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
    required void Function(PhoneAuthCredential) onAutoVerified,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),
      verificationCompleted: onAutoVerified,
      verificationFailed: (e) => onError(_friendlyError(e.code)),
      codeSent: (verificationId, _) => onCodeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  static Future<AuthResult> verifyPhoneOTP({
    required String verificationId,
    required String smsCode,
    required String name,
    required String phone,
    required String role,
  }) async {
    try {
      final cred = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final result = await _auth.signInWithCredential(cred);

      // Create Firestore profile if new user
      final doc = await _db.collection('users').doc(result.user!.uid).get();
      if (!doc.exists) {
        await _db.collection('users').doc(result.user!.uid).set({
          'uid':       result.user!.uid,
          'name':      name.trim(),
          'phone':     phone.trim(),
          'role':      role,
          'language':  'en',
          'smsEnabled': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      return AuthResult.success(result.user);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_friendlyError(e.code));
    }
  }

  // ── Sign Out ────────────────────────────────────────────────
  static Future<void> signOut() => _auth.signOut();

  // ── Fetch user profile from Firestore ──────────────────────
  static Future<Map<String, dynamic>?> getUserProfile() async {
    if (uid == null) return null;
    final doc = await _db.collection('users').doc(uid).get();
    return doc.data();
  }

  // ── Update profile ──────────────────────────────────────────
  static Future<void> updateProfile(Map<String, dynamic> data) async {
    if (uid == null) return;
    await _db.collection('users').doc(uid).update(data);
  }

  // ── Friendly error messages ─────────────────────────────────
  static String _friendlyError(String code) {
    return switch (code) {
      'email-already-in-use'   => 'This email is already registered.',
      'invalid-email'          => 'Please enter a valid email address.',
      'weak-password'          => 'Password must be at least 6 characters.',
      'user-not-found'         => 'No account found with this email.',
      'wrong-password'         => 'Incorrect password. Please try again.',
      'invalid-verification-code' => 'Invalid OTP code. Please try again.',
      'too-many-requests'      => 'Too many attempts. Please wait and retry.',
      'network-request-failed' => 'No internet connection.',
      _                        => 'Something went wrong. Please try again.',
    };
  }
}

// ── Result wrapper ───────────────────────────────────────────
class AuthResult {
  final bool    success;
  final User?   user;
  final String? error;

  const AuthResult._({required this.success, this.user, this.error});

  factory AuthResult.success(User? user) =>
      AuthResult._(success: true, user: user);

  factory AuthResult.failure(String error) =>
      AuthResult._(success: false, error: error);
}
