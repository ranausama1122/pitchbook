import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthResult {
  final bool success;
  final String? errorMessage;
  final UserModel? user;

  AuthResult({
    required this.success,
    this.errorMessage,
    this.user,
  });
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentFirebaseUser => _auth.currentUser;

  // ─────────────────────────────────────────
  // SIGN UP
  // ─────────────────────────────────────────
  Future<AuthResult> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    try {
      final UserCredential credential =
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? firebaseUser = credential.user;
      if (firebaseUser == null) {
        return AuthResult(
          success: false,
          errorMessage: 'Account creation failed. Please try again.',
        );
      }

      await firebaseUser.updateDisplayName(
          '$firstName $lastName');

      final UserModel newUser = UserModel(
        uid: firebaseUser.uid,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        email: email.trim().toLowerCase(),
        phone: phone.trim(),
        role: role, // FIX: role is 'player' or 'owner' — saved correctly
        createdAt: DateTime.now(),
      );

      // FIX: Use set with merge:false to ensure clean write
      await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .set(newUser.toMap());

      // FIX: Verify it was saved by reading back
      final saved = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (!saved.exists) {
        debugPrint('❌ User document was NOT saved to Firestore');
        return AuthResult(
          success: false,
          errorMessage: 'Failed to save user data. Please try again.',
        );
      }

      debugPrint('✅ User saved: ${newUser.email} | role: ${newUser.role}');
      return AuthResult(success: true, user: newUser);

    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth error: ${e.code}');
      return AuthResult(
        success: false,
        errorMessage: _handleFirebaseError(e.code),
      );
    } catch (e) {
      debugPrint('Signup error: $e');
      return AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred.',
      );
    }
  }

  // ─────────────────────────────────────────
  // LOGIN
  // FIX: Always fetch fresh Firestore doc for role
  // ─────────────────────────────────────────
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential =
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User? firebaseUser = credential.user;
      if (firebaseUser == null) {
        return AuthResult(
          success: false,
          errorMessage: 'Login failed. Please try again.',
        );
      }

      // FIX: Always fetch from Firestore — not from Firebase Auth
      // Firebase Auth does NOT store role — Firestore does
      final UserModel? userModel =
      await getUserFromFirestore(firebaseUser.uid);

      if (userModel == null) {
        debugPrint('❌ User doc not found in Firestore for uid: ${firebaseUser.uid}');
        return AuthResult(
          success: false,
          errorMessage: 'User data not found. Please sign up again.',
        );
      }

      debugPrint('✅ Login: ${userModel.email} | role: ${userModel.role}');
      return AuthResult(success: true, user: userModel);

    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuth error: ${e.code}');
      return AuthResult(
        success: false,
        errorMessage: _handleFirebaseError(e.code),
      );
    } catch (e) {
      debugPrint('Login error: $e');
      return AuthResult(
        success: false,
        errorMessage: 'An unexpected error occurred.',
      );
    }
  }

  // ─────────────────────────────────────────
  // GET USER FROM FIRESTORE
  // FIX: Added get options to force server fetch
  // ─────────────────────────────────────────
  Future<UserModel?> getUserFromFirestore(String uid) async {
    try {
      // FIX: Force server fetch — bypass local Firestore cache
      final DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(uid)
          .get(const GetOptions(source: Source.server));

      if (!doc.exists) {
        debugPrint('❌ No Firestore doc for uid: $uid');
        return null;
      }

      final data = doc.data() as Map<String, dynamic>;
      debugPrint('✅ Firestore user: ${data['email']} | role: ${data['role']}');
      return UserModel.fromMap(data);

    } catch (e) {
      // FIX: If server fetch fails (offline), try cache
      debugPrint('Server fetch failed, trying cache: $e');
      try {
        final DocumentSnapshot doc = await _firestore
            .collection('users')
            .doc(uid)
            .get(const GetOptions(source: Source.cache));

        if (!doc.exists) return null;
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      } catch (e2) {
        debugPrint('Cache fetch also failed: $e2');
        return null;
      }
    }
  }

  // ─────────────────────────────────────────
  // CHECK CURRENT SESSION
  // ─────────────────────────────────────────
  Future<UserModel?> checkCurrentSession() async {
    final User? firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return null;

    return await getUserFromFirestore(firebaseUser.uid);
  }

  // ─────────────────────────────────────────
  // LOGOUT
  // ─────────────────────────────────────────
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ─────────────────────────────────────────
  // FORGOT PASSWORD
  // ─────────────────────────────────────────
  Future<AuthResult> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return AuthResult(success: true);
    } on FirebaseAuthException catch (e) {
      return AuthResult(
        success: false,
        errorMessage: _handleFirebaseError(e.code),
      );
    }
  }

  // ─────────────────────────────────────────
  // ERROR CODE → FRIENDLY MESSAGE
  // ─────────────────────────────────────────
  String _handleFirebaseError(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'This email is already registered. Please login.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 8 characters.';
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check your network.';
      case 'user-disabled':
        return 'This account has been disabled.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}