import 'package:cinescope_movie_app/core/network/tmdb_service.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:flutter/widgets.dart';

class HomeProvider extends ChangeNotifier {
  // Store popular movies.
  final List<MovieModel> _popularMovies = [];

  // Store Trending Movies.
  final List<MovieModel> _trendingMovies = [];

  // Store Top Rated Movies.
  final List<MovieModel> _topRatedMovies = [];

  // Store Coming Soon Movies.
  final List<MovieModel> _comingSoonMovies = [];

  // Store Popular TV Shows.
  final List<MovieModel> _popularTvShows = [];

  // Store Recommended Movies.
  final List<MovieModel> _recommendedMovies = [];

  // Loading states.
  bool _isLoading = false;
  bool _isLoadingMore = false;

  // Error Message.
  String? _errorMessage;

  // Pagination.
  int _popularMoviesPage = 1;
  int _popularTvShowsPage = 1;

  bool _hasMoreMovies = true;
  bool _hasMoreTvShows = true;

  // Getters.
  List<MovieModel> get popularMovies => _popularMovies;

  List<MovieModel> get trendingMovies => _trendingMovies;

  List<MovieModel> get topRatedMovies => _topRatedMovies;

  List<MovieModel> get comingSoonMovies => _comingSoonMovies;

  List<MovieModel> get popularTvShows => _popularTvShows;

  List<MovieModel> get recommendedMovies => _recommendedMovies;

  bool get isLoading => _isLoading;

  bool get isLoadingMore => _isLoadingMore;

  String? get errorMessage => _errorMessage;

  // Check whether more titles are available.
  bool hasMoreTitles({required bool isMovies}) {
    return isMovies ? _hasMoreMovies : _hasMoreTvShows;
  }

  // Fetch popular movies from TMDB.
  Future<void> fetchPopularMovies() async {
    _isLoading = true;
    _errorMessage = null;

    _popularMoviesPage = 1;
    _hasMoreMovies = true;

    notifyListeners();

    try {
      final movies = await TmdbService.getPopularMovies();

      _popularMovies
        ..clear()
        ..addAll(movies);

      _hasMoreMovies = movies.length >= 20;
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch Trending movies from TMDB.
  Future<void> fetchTrendingMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final movies = await TmdbService.getTrendingMovies();

      _trendingMovies
        ..clear()
        ..addAll(movies);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch Top Rated movies from TMDB.
  Future<void> fetchTopRatedMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final movies = await TmdbService.getTopRatedMovies();

      _topRatedMovies
        ..clear()
        ..addAll(movies);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch Coming Soon movies from TMDB.
  Future<void> fetchComingSoonMovies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final movies = await TmdbService.getComingSoonMovies();

      _comingSoonMovies
        ..clear()
        ..addAll(movies);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch Popular TV Shows from TMDB.
  Future<void> fetchPopularTvShows() async {
    _isLoading = true;
    _errorMessage = null;

    _popularTvShowsPage = 1;
    _hasMoreTvShows = true;

    notifyListeners();

    try {
      final shows = await TmdbService.getPopularTvShows();

      _popularTvShows
        ..clear()
        ..addAll(shows);

      _hasMoreTvShows = shows.length >= 20;
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Fetch Recommended movies from TMDB.
  Future<void> fetchRecommendedMovies(int movieId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final movies = await TmdbService.getRecommendedMovies(movieId);

      _recommendedMovies
        ..clear()
        ..addAll(movies);
    } catch (e) {
      _errorMessage = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load more movies or TV shows.
  Future<void> loadMoreTitles({required bool isMovies}) async {
    // Prevent duplicate requests.
    if (_isLoadingMore) return;

    // Check whether more titles are available.
    if (!hasMoreTitles(isMovies: isMovies)) return;

    _isLoadingMore = true;
    notifyListeners();

    try {
      if (isMovies) {
        final nextPage = _popularMoviesPage + 1;

        final movies = await TmdbService.getPopularMovies(page: nextPage);

        if (movies.isEmpty) {
          _hasMoreMovies = false;
        } else {
          _popularMovies.addAll(movies);
          _popularMoviesPage = nextPage;

          _hasMoreMovies = movies.length >= 20;
        }
      } else {
        final nextPage = _popularTvShowsPage + 1;

        final shows = await TmdbService.getPopularTvShows(page: nextPage);

        if (shows.isEmpty) {
          _hasMoreTvShows = false;
        } else {
          _popularTvShows.addAll(shows);
          _popularTvShowsPage = nextPage;

          _hasMoreTvShows = shows.length >= 20;
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  String getMovieYear(String releaseDate) {
    final date = DateTime.tryParse(releaseDate.trim());

    return date != null ? date.year.toString() : 'Unknown';
  }

  // Filter movies by category.
  List<MovieModel> filterMovies(Category category) {
    switch (category) {
      case Category.trending:
        return _trendingMovies;

      case Category.popular:
        return _popularMovies;

      case Category.topRated:
        return _topRatedMovies;

      case Category.comingSoon:
        return _comingSoonMovies;

      case Category.popularTvShows:
        return _popularTvShows;

      case Category.recommended:
        return _recommendedMovies;
    }
  }
}
