import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/models.dart';

class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _db;

  AuthService(this._auth, this._db);

  User? get currentUser => _auth.currentUser;

  // ===============================
  // EMAIL SIGN UP
  // ===============================
  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
    required UserRole role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final user = AppUser(
      uid: cred.user!.uid,
      name: name,
      email: email,
      role: role,
    );

    await _db.collection('users').doc(cred.user!.uid).set({
  ...user.toMap(),
  'onboardingCompleted': false, // 👈 ADD THIS
  'createdAt': FieldValue.serverTimestamp(),
});

    return cred;
  }

  // ===============================
  // EMAIL SIGN IN
  // ===============================
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) =>
      _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

  // ===============================
  // LOGOUT
  // ===============================
  Future<void> signOut() => _auth.signOut();

  // ===============================
  // RESET PASSWORD (EMAIL)
  // ===============================
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        throw Exception('No account found for this email.');
      } else {
        rethrow;
      }
    }
  }

  // ===============================
  // GHANA PHONE VERIFICATION
  // ===============================
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId) codeSent,
    required Function(FirebaseAuthException e) verificationFailed,
    required Function(PhoneAuthCredential credential)
        verificationCompleted,
  }) async {

    // Convert local Ghana number (024xxxxxxx → +23324xxxxxxx)
    if (phoneNumber.startsWith('0')) {
      phoneNumber = '+233${phoneNumber.substring(1)}';
    }

    // Restrict to Ghana numbers only
    if (!phoneNumber.startsWith('+233')) {
      throw Exception('Only Ghana phone numbers are allowed.');
    }

    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: verificationCompleted,
      verificationFailed: verificationFailed,
      codeSent: (String verificationId, int? resendToken) {
        codeSent(verificationId);
      },
      codeAutoRetrievalTimeout: (String verificationId) {},
    );
  }

  // ===============================
  // SIGN IN WITH OTP
  // ===============================
  Future<UserCredential> signInWithOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    final cred = await _auth.signInWithCredential(credential);

    // Check if user exists in Firestore
    final doc = await _db.collection('users').doc(cred.user!.uid).get();

    if (!doc.exists) {
      // Create user document if first time login
      await _db.collection('users').doc(cred.user!.uid).set({
        'uid': cred.user!.uid,
        'phone': cred.user!.phoneNumber,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return cred;
  }
}