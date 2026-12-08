enum Category {
  trending,
  popular,
  topRated,
  comingSoon,
  popularTvShows,
  recommended;

  String get displayName {
    switch (this) {
      case Category.trending:
        return 'Trending';

      case Category.popular:
        return 'Popular';

      case Category.topRated:
        return 'Top Rated';

      case Category.comingSoon:
        return 'Coming Soon';

      case Category.popularTvShows:
        return 'Popular Tv Shows';

      case Category.recommended:
        return 'Recommended';
    }
  }
}

class MovieModel {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final String releaseDate;
  final List<int> genreIds;
  final Category category;

  const MovieModel({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.genreIds,
    required this.category,
  });

  factory MovieModel.fromJson(
    Map<String, dynamic> json, {
    required Category category,
  }) {
    return MovieModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      overview: json['overview'] ?? '',
      posterPath: json['poster_path'],
      backdropPath: json['backdrop_path'],
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate: json['release_date'] ?? '',
      genreIds: List<int>.from(json['genre_ids'] ?? []),
      category: category,
    );
  }
}
