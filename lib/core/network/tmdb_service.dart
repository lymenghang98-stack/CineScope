import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';

class TmdbService {
  static const String baseUrl = 'https://api.themoviedb.org/3';

  // Common request headers.
  static Map<String, String> get _headers => {
    'Authorization': 'Bearer ${dotenv.env['TMDB_ACCESS_TOKEN']}',
    'accept': 'application/json',
  };

  // Fetch JSON from TMDB.
  static Future<Map<String, dynamic>> _fetchJson(
    String endpoint, {
    int? page,
    Map<String, String>? queryParameters,
  }) async {
    final parameters = <String, String>{...?queryParameters};

    if (page != null) {
      parameters['page'] = page.toString();
    }

    final url = Uri.parse('$baseUrl$endpoint')
        .replace(queryParameters: parameters.isEmpty ? null : parameters);

    final response = await http.get(url, headers: _headers);

    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }

    throw Exception(
      'TMDB request failed: ${response.statusCode} ${response.body}',
    );
  }

  // Fetch movie lists.
  static Future<List<MovieModel>> _fetchMovies(
    String endpoint,
    Category category, {
    int page = 1,
  }) async {
    final data = await _fetchJson(endpoint, page: page);
    final List<dynamic> results = data['results'] ?? [];

    return results
        .map((item) => MovieModel.fromJson(item, category: category))
        .toList();
  }

  // Fetch TV show lists and map them to MovieModel.
  static Future<List<MovieModel>> _fetchTvShows(
    String endpoint,
    Category category, {
    int page = 1,
  }) async {
    final data = await _fetchJson(endpoint, page: page);
    final List<dynamic> results = data['results'] ?? [];

    return results.map((show) {
      return MovieModel.fromJson({
        ...show,
        'title': show['name'] ?? '',
        'release_date': show['first_air_date'] ?? '',
      }, category: category);
    }).toList();
  }

  // Popular movies.
  static Future<List<MovieModel>> getPopularMovies({int page = 1}) {
    return _fetchMovies('/movie/popular', Category.popular, page: page);
  }

  // Trending movies.
  static Future<List<MovieModel>> getTrendingMovies({int page = 1}) {
    return _fetchMovies('/trending/movie/week', Category.trending, page: page);
  }

  // Top rated movies.
  static Future<List<MovieModel>> getTopRatedMovies({int page = 1}) {
    return _fetchMovies('/movie/top_rated', Category.topRated, page: page);
  }

  // Upcoming movies.
  static Future<List<MovieModel>> getComingSoonMovies({int page = 1}) {
    return _fetchMovies('/movie/upcoming', Category.comingSoon, page: page);
  }

  // Popular TV shows.
  static Future<List<MovieModel>> getPopularTvShows({int page = 1}) {
    return _fetchTvShows('/tv/popular', Category.popularTvShows, page: page);
  }

  // Recommended movies.
  static Future<List<MovieModel>> getRecommendedMovies(
    int movieId, {
    int page = 1,
  }) {
    return _fetchMovies(
      '/movie/$movieId/recommendations',
      Category.recommended,
      page: page,
    );
  }

  // Get movie or TV show details.
  static Future<Map<String, dynamic>> getMovieDetails(
    int id, {
    bool isTvShow = false,
  }) {
    final type = isTvShow ? 'tv' : 'movie';
    return _fetchJson('/$type/$id');
  }

  // Get movie or TV show credits.

  static Future<Map<String, dynamic>> getMovieCredits(
    int id, {
    bool isTvShow = false,
  }) async {
    final type = isTvShow ? 'tv' : 'movie';

    final data = await _fetchJson('/$type/$id/credits');

    debugPrint('========== TMDB CREDITS ==========');
    debugPrint('Endpoint: /$type/$id/credits');
    debugPrint('Cast count: ${(data['cast'] as List?)?.length ?? 0}');
    debugPrint('Crew count: ${(data['crew'] as List?)?.length ?? 0}');
    debugPrint('==================================');

    return data;
  }

  // Get movie or TV show videos.
  static Future<Map<String, dynamic>> getMovieVideos(
    int id, {
    bool isTvShow = false,
  }) {
    final type = isTvShow ? 'tv' : 'movie';
    return _fetchJson('/$type/$id/videos');
  }

  // Get similar movies or TV shows.
  static Future<List<MovieModel>> getSimilarMovies(
    int id, {
    bool isTvShow = false,
    int page = 1,
  }) {
    if (isTvShow) {
      return _fetchTvShows('/tv/$id/similar', Category.recommended, page: page);
    }

    return _fetchMovies('/movie/$id/similar', Category.recommended, page: page);
  }

  // Get actor/person details.
  static Future<Map<String, dynamic>> getPersonDetails(int personId) {
    return _fetchJson('/person/$personId');
  }

  // Get all movies and TV shows associated with an actor.
  static Future<Map<String, dynamic>> getPersonCombinedCredits(int personId) {
    return _fetchJson('/person/$personId/combined_credits');
  }

  // Search movies, TV shows, or people.
  static Future<Map<String, dynamic>> searchContent(
    String query, {
    String type = 'multi',
    int page = 1,
  }) {
    return _fetchJson(
      '/search/$type',
      page: page,
      queryParameters: {'query': query, 'include_adult': 'false'},
    );
  }
}
