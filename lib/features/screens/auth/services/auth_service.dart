import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  // Register a new member.
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw Exception('Unable to create account.');
    }

    await user.updateDisplayName(name.trim());

    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': email.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Return to LoginScreen after registration.
    await _auth.signOut();

    return credential;
  }

  // Login with email and password.
  Future<UserCredential> login({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Login anonymously as a guest.
  Future<UserCredential> loginAsGuest() async {
    return _auth.signInAnonymously();
  }

  // Get profile information from Firestore.
  Future<Map<String, dynamic>?> getUserProfile(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();

    return document.data();
  }

  // Update the member's name.
  Future<void> updateProfile({required String name}) async {
    final user = _auth.currentUser;

    if (user == null || user.isAnonymous) {
      throw Exception('Only registered members can edit their profile.');
    }

    await user.updateDisplayName(name.trim());

    await _firestore.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': user.email,
    }, SetOptions(merge: true));

    await user.reload();
  }

  // Send Firebase password-reset email.
  Future<void> resetPassword(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // Logout.
  Future<void> logout() async {
    await _auth.signOut();
  }
}
