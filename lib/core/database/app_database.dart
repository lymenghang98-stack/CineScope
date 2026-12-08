import 'dart:convert';

import 'package:cinescope_movie_app/features/models/notification_model.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SavedContent {
  final MovieModel movie;
  final String mediaType;

  const SavedContent({required this.movie, required this.mediaType});
}

class AppDatabase {
  AppDatabase._internal();

  static final AppDatabase instance = AppDatabase._internal();

  static Database? _database;

  // Get the currently authenticated Firebase UID.
  String get _currentUserId {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('No authenticated Firebase user found.');
    }

    return user.uid;
  }

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'cinescope.db');

    return await openDatabase(
      path,
      version: 3,

      onCreate: (db, version) async {
        await _createFavoritesTable(db);
        await _createWatchlistTable(db);
        await _createNotificationsTable(db);
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createNotificationsTable(db);
        }

        if (oldVersion < 3) {
          await _migrateToVersion3(db);
        }
      },
    );
  }

  // ---------------- CREATE TABLES ----------------

  Future<void> _createFavoritesTable(Database db) async {
    await db.execute('''
      CREATE TABLE favorites (
        owner_id TEXT,
        id INTEGER NOT NULL,
        title TEXT NOT NULL,
        overview TEXT NOT NULL,
        poster_path TEXT,
        backdrop_path TEXT,
        vote_average REAL NOT NULL,
        release_date TEXT NOT NULL,
        genre_ids TEXT NOT NULL,
        category TEXT NOT NULL,
        media_type TEXT NOT NULL,
        PRIMARY KEY (owner_id, id, media_type)
      )
    ''');
  }

  Future<void> _createWatchlistTable(Database db) async {
    await db.execute('''
      CREATE TABLE watchlist (
        owner_id TEXT,
        id INTEGER NOT NULL,
        title TEXT NOT NULL,
        overview TEXT NOT NULL,
        poster_path TEXT,
        backdrop_path TEXT,
        vote_average REAL NOT NULL,
        release_date TEXT NOT NULL,
        genre_ids TEXT NOT NULL,
        category TEXT NOT NULL,
        media_type TEXT NOT NULL,
        PRIMARY KEY (owner_id, id, media_type)
      )
    ''');
  }

  Future<void> _createNotificationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        owner_id TEXT,
        icon TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        created_at TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ---------------- DATABASE MIGRATION ----------------

  Future<void> _migrateToVersion3(Database db) async {
    // Migrate favorites.
    await db.execute('ALTER TABLE favorites RENAME TO favorites_old');

    await _createFavoritesTable(db);

    await db.execute('''
      INSERT INTO favorites (
        owner_id, id, title, overview, poster_path,
        backdrop_path, vote_average, release_date,
        genre_ids, category, media_type
      )
      SELECT
        NULL, id, title, overview, poster_path,
        backdrop_path, vote_average, release_date,
        genre_ids, category, media_type
      FROM favorites_old
    ''');

    await db.execute('DROP TABLE favorites_old');

    // Migrate watchlist.
    await db.execute('ALTER TABLE watchlist RENAME TO watchlist_old');

    await _createWatchlistTable(db);

    await db.execute('''
      INSERT INTO watchlist (
        owner_id, id, title, overview, poster_path,
        backdrop_path, vote_average, release_date,
        genre_ids, category, media_type
      )
      SELECT
        NULL, id, title, overview, poster_path,
        backdrop_path, vote_average, release_date,
        genre_ids, category, media_type
      FROM watchlist_old
    ''');

    await db.execute('DROP TABLE watchlist_old');

    // Migrate notifications.
    await db.execute('ALTER TABLE notifications RENAME TO notifications_old');

    await _createNotificationsTable(db);

    await db.execute('''
      INSERT INTO notifications (
        id, owner_id, icon, title, message, created_at, is_read
      )
      SELECT
        id, NULL, icon, title, message, created_at, is_read
      FROM notifications_old
    ''');

    await db.execute('DROP TABLE notifications_old');
  }

  // ---------------- MOVIE CONVERSION ----------------

  Map<String, dynamic> _movieToMap(MovieModel movie, String mediaType) {
    return {
      'owner_id': _currentUserId,
      'id': movie.id,
      'title': movie.title,
      'overview': movie.overview,
      'poster_path': movie.posterPath,
      'backdrop_path': movie.backdropPath,
      'vote_average': movie.voteAverage,
      'release_date': movie.releaseDate,
      'genre_ids': jsonEncode(movie.genreIds),
      'category': movie.category.name,
      'media_type': mediaType,
    };
  }

  SavedContent _mapToSavedContent(Map<String, dynamic> map) {
    final category = Category.values.firstWhere(
      (value) => value.name == map['category'],
      orElse: () => Category.popular,
    );

    final movie = MovieModel.fromJson({
      'id': map['id'],
      'title': map['title'],
      'overview': map['overview'],
      'poster_path': map['poster_path'],
      'backdrop_path': map['backdrop_path'],
      'vote_average': map['vote_average'],
      'release_date': map['release_date'],
      'genre_ids': jsonDecode(map['genre_ids'] as String),
    }, category: category);

    return SavedContent(movie: movie, mediaType: map['media_type'] as String);
  }

  // ---------------- FAVORITES ----------------

  Future<void> addFavorite(
    MovieModel movie, {
    required String mediaType,
  }) async {
    final db = await database;

    await db.insert(
      'favorites',
      _movieToMap(movie, mediaType),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFavorite(int id, {required String mediaType}) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'owner_id = ? AND id = ? AND media_type = ?',
      whereArgs: [_currentUserId, id, mediaType],
    );
  }

  Future<bool> isFavorite(int id, {required String mediaType}) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'owner_id = ? AND id = ? AND media_type = ?',
      whereArgs: [_currentUserId, id, mediaType],
    );

    return result.isNotEmpty;
  }

  Future<List<SavedContent>> getFavorites() async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'owner_id = ?',
      whereArgs: [_currentUserId],
    );

    return result.map(_mapToSavedContent).toList();
  }

  // ---------------- WATCHLIST ----------------

  Future<void> addToWatchlist(
    MovieModel movie, {
    required String mediaType,
  }) async {
    final db = await database;

    await db.insert(
      'watchlist',
      _movieToMap(movie, mediaType),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> removeFromWatchlist(int id, {required String mediaType}) async {
    final db = await database;

    await db.delete(
      'watchlist',
      where: 'owner_id = ? AND id = ? AND media_type = ?',
      whereArgs: [_currentUserId, id, mediaType],
    );
  }

  Future<bool> isInWatchlist(int id, {required String mediaType}) async {
    final db = await database;

    final result = await db.query(
      'watchlist',
      where: 'owner_id = ? AND id = ? AND media_type = ?',
      whereArgs: [_currentUserId, id, mediaType],
    );

    return result.isNotEmpty;
  }

  Future<List<SavedContent>> getWatchlist() async {
    final db = await database;

    final result = await db.query(
      'watchlist',
      where: 'owner_id = ?',
      whereArgs: [_currentUserId],
    );

    return result.map(_mapToSavedContent).toList();
  }

  // ---------------- NOTIFICATIONS ----------------

  Future<int> addNotification(NotificationModel notification) async {
    final db = await database;

    return await db.insert('notifications', {
      ...notification.toMap(),
      'owner_id': _currentUserId,
    });
  }

  Future<List<NotificationModel>> getNotifications() async {
    final db = await database;

    final result = await db.query(
      'notifications',
      where: 'owner_id = ?',
      whereArgs: [_currentUserId],
      orderBy: 'created_at DESC',
    );

    return result.map((map) {
      return NotificationModel.fromMap(map);
    }).toList();
  }

  Future<int> markNotificationAsRead(int id) async {
    final db = await database;

    return await db.update(
      'notifications',
      {'is_read': 1},
      where: 'owner_id = ? AND id = ?',
      whereArgs: [_currentUserId, id],
    );
  }

  Future<int> markAllNotificationsAsRead() async {
    final db = await database;

    return await db.update(
      'notifications',
      {'is_read': 1},
      where: 'owner_id = ?',
      whereArgs: [_currentUserId],
    );
  }

  Future<int> clearNotifications() async {
    final db = await database;

    return await db.delete(
      'notifications',
      where: 'owner_id = ?',
      whereArgs: [_currentUserId],
    );
  }
}
