import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';

class WatchlistProvider extends ChangeNotifier {
  final AppDatabase _database = AppDatabase.instance;

  List<SavedContent> _watchlist = [];

  bool _isLoading = false;

  List<SavedContent> get watchlist => _watchlist;

  bool get isLoading => _isLoading;

  // Load watchlist from SQLite.
  Future<void> loadWatchlist() async {
    _isLoading = true;
    notifyListeners();

    try {
      _watchlist = await _database.getWatchlist();
    } catch (e) {
      debugPrint('Load watchlist error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Check whether an item is already in the watchlist.
  bool isInWatchlist(int id, String mediaType) {
    return _watchlist.any(
      (item) => item.movie.id == id && item.mediaType == mediaType,
    );
  }

  // Add an item to the watchlist.
  Future<void> addToWatchlist(
    MovieModel movie, {
    required String mediaType,
  }) async {
    await _database.addToWatchlist(movie, mediaType: mediaType);

    await loadWatchlist();
  }

  // Remove an item from the watchlist.
  Future<void> removeFromWatchlist(int id, {required String mediaType}) async {
    await _database.removeFromWatchlist(id, mediaType: mediaType);

    await loadWatchlist();
  }
}
