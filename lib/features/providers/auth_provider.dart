import 'dart:async';

import 'package:cinescope_movie_app/features/screens/auth/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  StreamSubscription<User?>? _authSubscription;

  User? _user;

  String _username = 'Guest';
  String _email = '';

  bool _isLoading = true;

  User? get user => _user;

  String get username => _username;

  String get email => _email;

  bool get isLoading => _isLoading;

  bool get isGuest => _user == null || _user!.isAnonymous;

  AuthProvider() {
    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      (user) async {
        _user = user;

        if (user == null) {
          _username = 'Guest';
          _email = '';
        } else if (user.isAnonymous) {
          _username = 'Guest';
          _email = '';
        } else {
          await _loadProfile(user);
        }

        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> _loadProfile(User user) async {
    try {
      final profile = await _authService.getUserProfile(user.uid);

      _username = profile?['name'] ?? user.displayName ?? 'CineScope User';

      _email = profile?['email'] ?? user.email ?? '';
    } catch (e) {
      _username = user.displayName ?? 'CineScope User';
      _email = user.email ?? '';
    }
  }

  Future<void> updateProfile({required String name}) async {
    await _authService.updateProfile(name: name);

    _username = name.trim();
    _user = FirebaseAuth.instance.currentUser;

    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
