import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:cinescope_movie_app/features/screens/widgets/movie_detail/full_cast_and_crew.dart';
import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:cinescope_movie_app/features/providers/favorite_provider.dart';
import 'package:cinescope_movie_app/features/providers/watchlist_provider.dart';
import 'package:cinescope_movie_app/core/network/tmdb_service.dart';

class MovieDetailScreen extends StatelessWidget {
  final MovieModel movie;

  const MovieDetailScreen({super.key, required this.movie});

  // Check whether the selected item is a TV show.
  bool get isTvShow => movie.category == Category.popularTvShows;

  // Format runtime.
  String _formatRuntime(dynamic runtime) {
    if (runtime == null || runtime == 0) return 'Unknown';

    final int totalMinutes = (runtime as num).toInt();
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;

    if (hours == 0) return '${minutes}m';

    return '${hours}h ${minutes}m';
  }

  // Format release date.
  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return 'Unknown';

    try {
      final parsedDate = DateTime.parse(date);

      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      return '${months[parsedDate.month - 1]} '
          '${parsedDate.day}, ${parsedDate.year}';
    } catch (_) {
      return date;
    }
  }

  // Format numbers with commas.
  String _formatNumber(dynamic number) {
    if (number == null || number == 0) {
      return 'Not available';
    }

    final value = (number as num).toInt();

    return value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }

  // Build TMDB image URL.
  String _imageUrl(String? path, {String size = 'w500'}) {
    if (path == null || path.isEmpty) return '';

    return 'https://image.tmdb.org/t/p/$size$path';
  }

  // Open YouTube trailer.
  Future<void> _openTrailer(String? videoKey) async {
    if (videoKey == null || videoKey.isEmpty) return;

    final url = Uri.parse('https://www.youtube.com/watch?v=$videoKey');

    await launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    // Movie or TV show media type.
    final mediaType = isTvShow ? 'tv' : 'movie';

    return FutureBuilder<List<dynamic>>(
      future: Future.wait<dynamic>([
        TmdbService.getMovieDetails(movie.id, isTvShow: isTvShow),
        TmdbService.getMovieCredits(movie.id, isTvShow: isTvShow),
        TmdbService.getMovieVideos(movie.id, isTvShow: isTvShow),
        TmdbService.getSimilarMovies(movie.id, isTvShow: isTvShow),
      ]),
      builder: (context, snapshot) {
        // ---------- LOADING ----------
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: const Center(
              child: CircularProgressIndicator(color: AppColor.primary),
            ),
          );
        }

        // ---------- ERROR ----------
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            appBar: AppBar(
              title: Text(isTvShow ? 'TV Show Details' : 'Movie Details'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: AppColor.error,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Failed to load details',
                      style: textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MovieDetailScreen(movie: movie),
                          ),
                        );
                      },
                      child: const Text('Try Again'),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: Text('No details found')));
        }

        // ---------- API RESPONSES ----------
        final details = snapshot.data![0] as Map<String, dynamic>;
        final credits = snapshot.data![1] as Map<String, dynamic>;
        final videos = snapshot.data![2] as Map<String, dynamic>;
        final similar = snapshot.data![3] as List<MovieModel>;

        // ---------- GENRES ----------
        final List<dynamic> genres = details['genres'] ?? [];

        // ---------- PRODUCTION COMPANIES ----------
        final List<dynamic> productionCompanies =
            details['production_companies'] ?? [];

        final productionNames = productionCompanies
            .map((company) => company['name'].toString())
            .join(', ');

        // ---------- RELEASE DATE ----------
        final releaseDate =
            details[isTvShow ? 'first_air_date' : 'release_date']?.toString() ??
            '';

        // ---------- TITLE ----------
        final title = details[isTvShow ? 'name' : 'title'] ?? movie.title;

        // ---------- RUNTIME ----------
        final dynamic runtime;

        if (isTvShow) {
          final List<dynamic> episodeRuntime =
              details['episode_run_time'] ?? [];

          runtime = episodeRuntime.isNotEmpty ? episodeRuntime.first : null;
        } else {
          runtime = details['runtime'];
        }

        // ---------- MOVIE INFORMATION ----------
        final info = [
          {
            'label': isTvShow ? 'First Air Date' : 'Release Date',
            'value': _formatDate(releaseDate),
          },
          {'label': 'Status', 'value': details['status'] ?? 'Unknown'},
          {
            'label': 'Original Language',
            'value': (details['original_language'] ?? 'Unknown')
                .toString()
                .toUpperCase(),
          },
          {
            'label': isTvShow ? 'Episode Runtime' : 'Runtime',
            'value': _formatRuntime(runtime),
          },
          {
            'label': isTvShow ? 'Seasons' : 'Budget',
            'value': isTvShow
                ? '${details['number_of_seasons'] ?? 'Unknown'}'
                : '\$${_formatNumber(details['budget'])}',
          },
          {
            'label': isTvShow ? 'Episodes' : 'Revenue',
            'value': isTvShow
                ? '${details['number_of_episodes'] ?? 'Unknown'}'
                : '\$${_formatNumber(details['revenue'])}',
          },
          {
            'label': 'Production',
            'value': productionNames.isEmpty
                ? 'Not available'
                : productionNames,
          },
        ];

        // ---------- CAST ----------
        final List<dynamic> cast = credits['cast'] ?? [];
        final displayedCast = cast.take(3).toList();

        // ---------- VIDEOS AND TRAILERS ----------
        final List<dynamic> videoList = videos['results'] ?? [];

        final trailer = videoList.firstWhere(
          (video) => video['site'] == 'YouTube' && video['type'] == 'Trailer',
          orElse: () => videoList.firstWhere(
            (video) => video['site'] == 'YouTube',
            orElse: () => null,
          ),
        );

        // ---------- IMAGES ----------
        final posterPath = details['poster_path'] ?? movie.posterPath;
        final backdropPath = details['backdrop_path'] ?? movie.backdropPath;

        // ---------- RELEASE YEAR ----------
        final releaseYear = releaseDate.length >= 4
            ? releaseDate.substring(0, 4)
            : 'Unknown';

        // ---------- RATING ----------
        final voteAverage =
            (details['vote_average'] as num?)?.toDouble() ?? 0.0;

        final voteCount = details['vote_count'] ?? 0;

        // ---------- OVERVIEW ----------
        final overview = details['overview']?.toString().isNotEmpty == true
            ? details['overview'].toString()
            : 'No overview available.';

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- HEADER ----------
                Stack(
                  children: [
                    Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHighest,
                        image:
                            backdropPath != null &&
                                backdropPath.toString().isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(
                                  _imageUrl(backdropPath, size: 'w780'),
                                ),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                    ),
                    Container(
                      height: 300,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color.fromARGB(70, 0, 0, 0),
                            Color.fromARGB(190, 0, 0, 0),
                          ],
                        ),
                      ),
                    ),

                    // Back button.
                    Positioned(
                      top: 40,
                      left: 16,
                      child: GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            shape: BoxShape.circle,
                            border: BoxBorder.all(
                              color: Theme.of(context).colorScheme.primary,
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),

                    // Share button.
                    Positioned(
                      top: 40,
                      right: 16,
                      child: Container(
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                          border: BoxBorder.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 1.5,
                          ),
                        ),
                        child: const Icon(
                          Icons.share,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(
                        top: 210,
                        left: 16,
                        right: 16,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Poster.
                          Container(
                            width: 130,
                            height: 180,
                            decoration: BoxDecoration(
                              color: colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(10),
                              image:
                                  posterPath != null &&
                                      posterPath.toString().isNotEmpty
                                  ? DecorationImage(
                                      image: NetworkImage(
                                        _imageUrl(posterPath),
                                      ),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            child: posterPath == null
                                ? const Icon(
                                    Icons.movie,
                                    size: 40,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey,

                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        isTvShow ? 'TV SHOW' : 'MOVIE',
                                        style: textTheme.headlineLarge
                                            ?.copyWith(
                                              fontSize: 14,
                                              color: Colors.white,
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        '$releaseYear  ${_formatRuntime(runtime)}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  title.toString(),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.displayLarge?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,

                                    fontWeight: FontWeight.bold,
                                    fontSize: 28,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.star,
                                      color: AppColor.rating,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      voteAverage.toStringAsFixed(1),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: AppColor.rating,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Expanded(
                                      child: Text(
                                        '(${_formatNumber(voteCount)} votes)',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ---------- GENRES ----------
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: genres.map((genre) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colorScheme.surface,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Theme.of(context).colorScheme.primary,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              genre['name'].toString(),
                              style: textTheme.labelLarge?.copyWith(
                                color: colorScheme.onSurface,
                                fontSize: 14,
                              ),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 16),

                      // ---------- BUTTONS ----------
                      Row(
                        children: [
                          // Watch Trailer.
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: trailer == null
                                  ? null
                                  : () => _openTrailer(
                                      trailer['key']?.toString(),
                                    ),
                              icon: const Icon(Icons.play_arrow),
                              label: Text(
                                'Watch Trailer',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColor.lightText,
                                  fontSize: 16,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColor.primary,
                                foregroundColor: AppColor.lightText,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // ---------- FAVORITE BUTTON ----------
                          Expanded(
                            child: Consumer<FavoriteProvider>(
                              builder: (context, favoriteProvider, child) {
                                final isFavorited = favoriteProvider.isFavorite(
                                  movie.id,
                                  mediaType,
                                );

                                return GestureDetector(
                                  onTap: () async {
                                    final provider = context
                                        .read<FavoriteProvider>();

                                    if (isFavorited) {
                                      await provider.removeFavorite(
                                        movie.id,
                                        mediaType: mediaType,
                                      );
                                    } else {
                                      await provider.addFavorite(
                                        movie,
                                        mediaType: mediaType,
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          isFavorited
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: isFavorited
                                              ? AppColor.error
                                              : colorScheme.onSurface,
                                          size: 18,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isFavorited
                                              ? 'Favorited'
                                              : 'Favorite',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),

                          const SizedBox(width: 8),

                          // ---------- WATCHLIST BUTTON ----------
                          Expanded(
                            child: Consumer<WatchlistProvider>(
                              builder: (context, watchlistProvider, child) {
                                final isInWatchlist = watchlistProvider
                                    .isInWatchlist(movie.id, mediaType);

                                return GestureDetector(
                                  onTap: () async {
                                    final provider = context
                                        .read<WatchlistProvider>();

                                    if (isInWatchlist) {
                                      await provider.removeFromWatchlist(
                                        movie.id,
                                        mediaType: mediaType,
                                      );
                                    } else {
                                      await provider.addToWatchlist(
                                        movie,
                                        mediaType: mediaType,
                                      );
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.surface,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Column(
                                      children: [
                                        Icon(
                                          isInWatchlist
                                              ? Icons.bookmark
                                              : Icons.bookmark_border,
                                          color: isInWatchlist
                                              ? AppColor.rating
                                              : colorScheme.onSurface,
                                          size: 18,
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          isInWatchlist ? 'Added' : 'Watchlist',
                                          style: textTheme.labelSmall?.copyWith(
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ), // IMPORTANT: Close the buttons Row here.

                      const SizedBox(height: 20),

                      // ---------- OVERVIEW ----------
                      Text(
                        'Overview',
                        style: textTheme.headlineSmall?.copyWith(
                          color: colorScheme.onSurface,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        overview,
                        style: textTheme.bodyMedium?.copyWith(
                          fontSize: 16,
                          color: colorScheme.onSurface.withValues(alpha: 0.65),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ---------- SCORE CARD ----------
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TMDB User Score',
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 16,
                                    color: colorScheme.onSurface.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      voteAverage.toStringAsFixed(1),
                                      style: textTheme.displayLarge?.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    Text(
                                      ' / 10',
                                      style: textTheme.headlineLarge?.copyWith(
                                        fontSize: 24,
                                        color: colorScheme.onSurface.withValues(
                                          alpha: 0.65,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Based on ${_formatNumber(voteCount)} ratings',
                                  style: textTheme.bodySmall?.copyWith(
                                    fontSize: 16,
                                    color: colorScheme.onSurface.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              width: 70,
                              height: 70,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 70,
                                    height: 70,
                                    child: CircularProgressIndicator(
                                      value: (voteAverage / 10).clamp(0.0, 1.0),
                                      strokeWidth: 5,
                                      color: AppColor.rating,
                                      backgroundColor: AppColor.border,
                                    ),
                                  ),
                                  Text(
                                    '${(voteAverage * 10).round()}%',
                                    style: textTheme.titleMedium?.copyWith(
                                      color: colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ---------- MOVIE INFORMATION ----------
                      Text(
                        isTvShow ? 'TV Show Information' : 'Movie Information',
                        style: textTheme.headlineLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColor.border),
                        ),
                        child: GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          childAspectRatio: 3,
                          children: info.map((item) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['label']!,
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: colorScheme.onSurface.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  item['value']!,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ---------- CAST & CREW ----------
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Cast & Crew',
                            style: textTheme.headlineLarge?.copyWith(
                              color: colorScheme.onSurface,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => FullCastAndCrew(movie: movie),
                              ),
                            ),
                            child: Text(
                              'View All Cast',
                              style: textTheme.headlineSmall?.copyWith(
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      if (displayedCast.isEmpty)
                        const Text('Cast information unavailable')
                      else
                        Row(
                          children: displayedCast.map((person) {
                            final profilePath = person['profile_path'];

                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: colorScheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColor.border),
                                ),
                                child: Column(
                                  children: [
                                    CircleAvatar(
                                      radius: 48,
                                      backgroundColor:
                                          colorScheme.surfaceContainerHighest,
                                      backgroundImage: profilePath != null
                                          ? NetworkImage(
                                              _imageUrl(
                                                profilePath,
                                                size: 'w185',
                                              ),
                                            )
                                          : null,
                                      child: profilePath == null
                                          ? Icon(
                                              Icons.person,
                                              color: colorScheme.onSurface,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      person['name'] ?? 'Unknown',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: colorScheme.onSurface,
                                      ),
                                    ),
                                    Text(
                                      person['character'] ?? 'Unknown',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodySmall?.copyWith(
                                        color: colorScheme.onSurface.withValues(
                                          alpha: 0.65,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                      const SizedBox(height: 20),

                      // ---------- VIDEOS & TRAILERS ----------
                      Text(
                        'Videos & Trailers',
                        style: textTheme.headlineLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: trailer == null
                            ? null
                            : () => _openTrailer(trailer['key']?.toString()),
                        child: Container(
                          height: 200,
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image:
                                backdropPath != null &&
                                    backdropPath.toString().isNotEmpty
                                ? DecorationImage(
                                    fit: BoxFit.cover,
                                    image: NetworkImage(
                                      _imageUrl(backdropPath),
                                    ),
                                  )
                                : null,
                          ),
                          child: Stack(
                            children: [
                              Center(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: const BoxDecoration(
                                    color: AppColor.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    trailer == null
                                        ? Icons.videocam_off
                                        : Icons.play_arrow,
                                    size: 28,
                                    color: AppColor.lightText,
                                  ),
                                ),
                              ),
                              Align(
                                alignment: Alignment.bottomLeft,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      trailer == null
                                          ? 'NO VIDEO AVAILABLE'
                                          : (trailer['type'] ?? 'VIDEO')
                                                .toString()
                                                .toUpperCase(),
                                      style: textTheme.labelLarge?.copyWith(
                                        color: AppColor.primary80,
                                      ),
                                    ),
                                    Text(
                                      trailer == null
                                          ? 'No videos available'
                                          : trailer['name'] ?? 'Movie Trailer',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelLarge?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // ---------- SIMILAR MOVIES ----------
                      Text(
                        isTvShow ? 'Similar TV Shows' : 'Similar Movies',
                        style: textTheme.headlineLarge?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 250,
                        child: similar.isEmpty
                            ? const Center(
                                child: Text('No similar titles found'),
                              )
                            : ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: similar.length,
                                itemBuilder: (context, index) {
                                  final similarMovie = similar[index];

                                  return GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => MovieDetailScreen(
                                            movie: similarMovie,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: 150,
                                      margin: const EdgeInsets.only(right: 10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                color: colorScheme
                                                    .surfaceContainerHighest,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                image:
                                                    similarMovie.posterPath !=
                                                        null
                                                    ? DecorationImage(
                                                        image: NetworkImage(
                                                          _imageUrl(
                                                            similarMovie
                                                                .posterPath,
                                                          ),
                                                        ),
                                                        fit: BoxFit.cover,
                                                      )
                                                    : null,
                                              ),
                                              child:
                                                  similarMovie.posterPath ==
                                                      null
                                                  ? Icon(
                                                      Icons.movie,
                                                      size: 30,
                                                      color:
                                                          colorScheme.onSurface,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            similarMovie.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: colorScheme.onSurface,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          Text(
                                            similarMovie.releaseDate.length >= 4
                                                ? similarMovie.releaseDate
                                                      .substring(0, 4)
                                                : 'Unknown',
                                            style: textTheme.headlineLarge
                                                ?.copyWith(
                                                  fontSize: 16,
                                                  color: colorScheme.onSurface
                                                      .withValues(alpha: 0.65),
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
