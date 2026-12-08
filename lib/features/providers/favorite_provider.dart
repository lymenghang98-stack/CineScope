import 'dart:async';

import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';

class FavoriteProvider extends ChangeNotifier {
  final AppDatabase _database = AppDatabase.instance;

  StreamSubscription<User?>? _authSubscription;

  List<SavedContent> _favorites = [];

  bool _isLoading = false;

  List<SavedContent> get favorites => _favorites;

  bool get isLoading => _isLoading;

  FavoriteProvider() {
    _listenToAuthChanges();
  }

  // Listen for Guest and account changes.
  void _listenToAuthChanges() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _favorites.clear();
        notifyListeners();
      } else {
        loadFavorites();
      }
    });
  }

  // Load favorites belonging to the current Firebase user.
  Future<void> loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _favorites.clear();
      _isLoading = false;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _favorites = await _database.getFavorites();
    } catch (e) {
      debugPrint('Load favorites error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Check whether a movie or TV show is a favorite.
  bool isFavorite(int id, String mediaType) {
    return _favorites.any(
      (item) => item.movie.id == id && item.mediaType == mediaType,
    );
  }

  // Add a favorite.
  Future<void> addFavorite(
    MovieModel movie, {
    required String mediaType,
  }) async {
    await _database.addFavorite(movie, mediaType: mediaType);

    await loadFavorites();
  }

  // Remove a favorite.
  Future<void> removeFavorite(int id, {required String mediaType}) async {
    await _database.removeFavorite(id, mediaType: mediaType);

    await loadFavorites();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
