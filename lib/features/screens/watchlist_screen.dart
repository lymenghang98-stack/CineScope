
import 'package:cinescope_movie_app/features/screens/movie_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/providers/watchlist_provider.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final tabs = ['All', 'Movies', 'TV Shows'];

    return Consumer<WatchlistProvider>(
      builder: (context, watchlistProvider, child) {
        final watchlist = watchlistProvider.watchlist;

        final shown = watchlist.where((item) {
          if (selectedTab == 1) {
            return item.mediaType == 'movie';
          }

          if (selectedTab == 2) {
            return item.mediaType == 'tv';
          }

          return true;
        }).toList();

        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- HEADER ----------
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHighest,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colorScheme.outlineVariant,
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            size: 20,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'My Watchlist',
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Keep track of what you want to watch.',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // ---------- TABS ----------
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colorScheme.outlineVariant,
                      ),
                    ),
                    child: Row(
                      children: List.generate(tabs.length, (i) {
                        final isSelected = selectedTab == i;

                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedTab = i;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? colorScheme.surface
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  tabs[i],
                                  style: textTheme.labelLarge?.copyWith(
                                    fontSize: 13,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? colorScheme.onSurface
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // ---------- LOADING ----------
                  if (watchlistProvider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: CircularProgressIndicator(),
                      ),
                    )

                  // ---------- EMPTY STATE ----------
                  else if (shown.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 50),
                        child: Column(
                          children: [
                            Icon(
                              Icons.bookmark_border,
                              size: 52,
                              color: colorScheme.onSurfaceVariant,
                            ),

                            const SizedBox(height: 14),

                            Text(
                              selectedTab == 1
                                  ? 'No movies in your watchlist'
                                  : selectedTab == 2
                                      ? 'No TV shows in your watchlist'
                                      : 'Your watchlist is empty',
                              textAlign: TextAlign.center,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colorScheme.onSurface,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              'Add movies or TV shows to watch later.',
                              textAlign: TextAlign.center,
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )

                  // ---------- LIST ----------
                  else
                    ...shown.map((item) {
                      final movie = item.movie;

                      final year = movie.releaseDate.isNotEmpty
                          ? movie.releaseDate.split('-').first
                          : 'N/A';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colorScheme.outlineVariant,
                          ),
                        ),
                        child: Row(
                          children: [
                            // ---------- POSTER ----------
                            Container(
                              width: 58,
                              height: 86,
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: movie.posterPath != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.network(
                                        'https://image.tmdb.org/t/p/w200${movie.posterPath}',
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) {
                                          return Icon(
                                            item.mediaType == 'movie'
                                                ? Icons.movie
                                                : Icons.tv,
                                            color: colorScheme.onSurfaceVariant,
                                          );
                                        },
                                      ),
                                    )
                                  : Icon(
                                      item.mediaType == 'movie'
                                          ? Icons.movie
                                          : Icons.tv,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                            ),

                            const SizedBox(width: 12),

                            // ---------- DETAILS ----------
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    movie.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleMedium?.copyWith(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  Row(
                                    children: [
                                      Text(
                                        year,
                                        style: textTheme.bodySmall?.copyWith(
                                          fontSize: 12,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                      ),

                                      const SizedBox(width: 10),

                                      const Icon(
                                        Icons.star,
                                        color: AppColor.rating,
                                        size: 15,
                                      ),

                                      const SizedBox(width: 3),

                                      Text(
                                        movie.voteAverage.toStringAsFixed(1),
                                        style: textTheme.labelMedium?.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: AppColor.rating,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 14),

                                  Divider(
                                    height: 1,
                                    color: colorScheme.outlineVariant,
                                  ),

                                  const SizedBox(height: 10),

                                  Row(
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => MovieDetailScreen(
                                                movie: movie,
                                              ),
                                            ),
                                          );
                                        },
                                        child: Text(
                                          'View Details',
                                          style: textTheme.labelLarge?.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColor.primary,
                                          ),
                                        ),
                                      ),

                                      const SizedBox(width: 16),

                                      GestureDetector(
                                        onTap: () async {
                                          await watchlistProvider
                                              .removeFromWatchlist(
                                            movie.id,
                                            mediaType: item.mediaType,
                                          );
                                        },
                                        child: Text(
                                          'Remove',
                                          style: textTheme.labelLarge?.copyWith(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: colorScheme.error,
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
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
