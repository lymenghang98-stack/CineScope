import 'dart:async';

import 'package:cinescope_movie_app/features/screens/widgets/movie_detail/actor_detail.dart';
import 'package:flutter/material.dart';

import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:cinescope_movie_app/core/network/tmdb_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  int selectedTab = 0;

  final TextEditingController searchController = TextEditingController();

  Timer? searchTimer;

  String searchQuery = '';

  Future<Map<String, dynamic>>? searchFuture;

  late Future<List<List<MovieModel>>> trendingFuture;

  final List<String> popular = [
    'Dune',
    'Severance',
    'Zendaya',
    'Oppenheimer',
    'Shōgun',
    'Interstellar',
  ];

  final List<String> tabs = ['All', 'Movies', 'TV Shows', 'People'];

  @override
  void initState() {
    super.initState();

    trendingFuture = Future.wait<List<MovieModel>>([
      TmdbService.getTrendingMovies(),
      TmdbService.getPopularTvShows(),
    ]);
  }

  @override
  void dispose() {
    searchTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  // ---------- SEARCH ----------
  void onSearchChanged(String value) {
    searchTimer?.cancel();

    setState(() {
      searchQuery = value.trim();
      searchFuture = null;
    });

    if (searchQuery.isEmpty) {
      return;
    }

    searchTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;

      final searchType = ['multi', 'movie', 'tv', 'person'][selectedTab];

      setState(() {
        searchFuture = TmdbService.searchContent(searchQuery, type: searchType);
      });
    });
  }

  // ---------- POPULAR SEARCH ----------
  void selectPopularSearch(String value) {
    searchController.text = value;
    onSearchChanged(value);
  }

  // ---------- IMAGE URL ----------
  String? getImageUrl(dynamic path, {String size = 'w185'}) {
    if (path == null || path.toString().isEmpty) {
      return null;
    }

    return 'https://image.tmdb.org/t/p/$size$path';
  }

  // ---------- YEAR ----------
  String getYear(dynamic date) {
    if (date == null || date.toString().isEmpty) {
      return 'Unknown';
    }

    final value = date.toString();

    return value.length >= 4 ? value.substring(0, 4) : 'Unknown';
  }

  // ---------- TITLE ----------
  String getTitle(Map<String, dynamic> item) {
    return item['title'] ?? item['name'] ?? 'Unknown';
  }

  // ---------- CHANGE TAB ----------
  void changeTab(int index) {
    setState(() {
      selectedTab = index;
      searchFuture = null;
    });

    if (searchQuery.isNotEmpty) {
      searchTimer?.cancel();

      final searchType = ['multi', 'movie', 'tv', 'person'][selectedTab];

      searchTimer = Timer(const Duration(milliseconds: 300), () {
        if (!mounted) return;

        setState(() {
          searchFuture = TmdbService.searchContent(
            searchQuery,
            type: searchType,
          );
        });
      });
    }
  }

  // ---------- TRENDING CARD ----------
  Widget buildTrendingCard(
    MovieModel movie, {
    required bool isTvShow,
    required Color cardColor,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
  }) {
    final posterUrl = getImageUrl(movie.posterPath, size: 'w185');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 100,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
              image: posterUrl != null
                  ? DecorationImage(
                      image: NetworkImage(posterUrl),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: posterUrl == null
                ? Icon(
                    isTvShow ? Icons.tv : Icons.movie,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  )
                : null,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movie.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(101, 158, 158, 158),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        isTvShow ? 'TV Series' : 'Movie',
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      getYear(movie.releaseDate),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    const Icon(Icons.star, color: AppColor.rating, size: 14),

                    const SizedBox(width: 4),

                    Text(
                      movie.voteAverage.toStringAsFixed(1),
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColor.rating,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------- SEARCH RESULT CARD ----------
  Widget buildSearchResultCard(
    Map<String, dynamic> item,
    Color cardColor,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    final mediaType =
        item['media_type'] ??
        (selectedTab == 1
            ? 'movie'
            : selectedTab == 2
            ? 'tv'
            : 'person');

    final isPerson = mediaType == 'person';

    final imagePath = isPerson ? item['profile_path'] : item['poster_path'];

    final imageUrl = getImageUrl(imagePath, size: 'w185');

    final title = getTitle(item);

    final year = getYear(item['release_date'] ?? item['first_air_date']);

    final rating = item['vote_average'];

    return GestureDetector(
      onTap: isPerson
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ActorDetail(personId: item['id'] as int),
                ),
              );
            }
          : null,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 70,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(6),
                image: imageUrl != null
                    ? DecorationImage(
                        image: NetworkImage(imageUrl),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: imageUrl == null
                  ? Icon(
                      isPerson
                          ? Icons.person
                          : mediaType == 'tv'
                          ? Icons.tv
                          : Icons.movie,
                      color: colorScheme.onSurfaceVariant,
                      size: 22,
                    )
                  : null,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(height: 4),

                  if (isPerson) ...[
                    Text(
                      item['known_for_department'] ?? 'Person',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),

                    if (item['known_for'] is List &&
                        (item['known_for'] as List).isNotEmpty)
                      Text(
                        (item['known_for'] as List)
                            .map((e) => getTitle(Map<String, dynamic>.from(e)))
                            .take(2)
                            .join(', '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ] else ...[
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            mediaType == 'tv' ? 'TV Series' : 'Movie',
                            style: textTheme.labelSmall?.copyWith(
                              fontSize: 9,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Text(
                          year,
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 10,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    if (rating != null)
                      Row(
                        children: [
                          const Icon(
                            Icons.star,
                            color: AppColor.rating,
                            size: 12,
                          ),

                          const SizedBox(width: 4),

                          Text(
                            (rating as num).toStringAsFixed(1),
                            style: textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColor.rating,
                            ),
                          ),
                        ],
                      ),
                  ],
                ],
              ),
            ),

            if (isPerson)
              Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
          ],
        ),
      ),
    );
  }

  // ---------- SEARCH RESULTS ----------
  Widget buildSearchResults(
    Color cardColor,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    if (searchFuture == null) {
      return const SizedBox.shrink();
    }

    return FutureBuilder<Map<String, dynamic>>(
      future: searchFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.all(30),
            child: Center(
              child: Text(
                'Something went wrong. Please try again.',
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
              ),
            ),
          );
        }

        final results = snapshot.data?['results'] as List<dynamic>? ?? [];

        if (results.isEmpty) {
          return Padding(
            padding: const EdgeInsets.all(30),
            child: Center(
              child: Text(
                'No results found for "$searchQuery"',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Search Results (${results.length})',
              style: textTheme.titleLarge?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 10),

            ...results.map((item) {
              return buildSearchResultCard(
                Map<String, dynamic>.from(item),
                cardColor,
                colorScheme,
                textTheme,
              );
            }),
          ],
        );
      },
    );
  }

  // ---------- TRENDING SECTIONS ----------
  Widget buildTrendingSections(
    Color cardColor,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    return FutureBuilder<List<List<MovieModel>>>(
      future: trendingFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Failed to load trending content',
              style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final trendingMovies = snapshot.data![0];
        final trendingTv = snapshot.data![1];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- TRENDING MOVIES ----------
            if (selectedTab == 0 || selectedTab == 1) ...[
              Text(
                'Trending Movies',
                style: textTheme.displayLarge?.copyWith(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 10),

              ...trendingMovies.map((movie) {
                return buildTrendingCard(
                  movie,
                  isTvShow: false,
                  cardColor: cardColor,
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                );
              }),

              const SizedBox(height: 10),
            ],

            // ---------- TRENDING TV SHOWS ----------
            if (selectedTab == 0 || selectedTab == 2) ...[
              Text(
                'Trending TV Shows',
                style: textTheme.titleLarge?.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 10),

              ...trendingTv.map((show) {
                return buildTrendingCard(
                  show,
                  isTvShow: true,
                  cardColor: cardColor,
                  colorScheme: colorScheme,
                  textTheme: textTheme,
                );
              }),
            ],

            if (selectedTab == 3)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Center(
                  child: Text(
                    'Search for people above',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- TITLE ----------
              Text(
                'Search',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 14),

              // ---------- SEARCH BOX ----------
              TextField(
                controller: searchController,
                onChanged: onSearchChanged,

                decoration: InputDecoration(
                  hintText: 'Search movies, TV shows, or people...',
                  hintStyle: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),

                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            searchController.clear();
                            onSearchChanged('');
                          },
                          icon: Icon(
                            Icons.close,
                            size: 18,
                            color: Theme.of(context).colorScheme.surface,
                          ),
                        )
                      : null,

                  filled: true,
                  fillColor: const Color.fromARGB(88, 158, 158, 158),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ---------- TABS ----------
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(80, 158, 158, 158),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: List.generate(tabs.length, (i) {
                    return Expanded(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => changeTab(i),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: selectedTab == i
                                  ? AppColor.primary
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                tabs[i],
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      fontSize: 16,
                                      fontWeight: selectedTab == i
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: selectedTab == i
                                          ? Theme.of(context)
                                                .colorScheme
                                                .surface
                                          : Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 20),
              // ---------- POPULAR SEARCHES ----------
              if (searchQuery.isEmpty) ...[
                Text(
                  'Popular Searches',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 28,
                  ),
                ),
                const SizedBox(height: 10),

                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: popular.map((p) {
                    return GestureDetector(
                      onTap: () => selectPopularSearch(p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(59, 158, 158, 158),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                        child: Text(
                          p,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                buildTrendingSections(
                  AppColor.cardColor,
                  Theme.of(context).colorScheme,
                  Theme.of(context).textTheme,
                ),
              ] else ...[
                buildSearchResults(
                  AppColor.cardColor,
                  Theme.of(context).colorScheme,
                  Theme.of(context).textTheme,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
