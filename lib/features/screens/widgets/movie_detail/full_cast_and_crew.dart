import 'package:cinescope_movie_app/features/screens/widgets/movie_detail/actor_detail.dart';
import 'package:flutter/material.dart';

import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:cinescope_movie_app/core/network/tmdb_service.dart';

class FullCastAndCrew extends StatefulWidget {
  final MovieModel movie;

  const FullCastAndCrew({super.key, required this.movie});

  @override
  State<FullCastAndCrew> createState() => _FullCastPageState();
}

class _FullCastPageState extends State<FullCastAndCrew> {
  int selectedTab = 0;

  late Future<Map<String, dynamic>> creditsFuture;

  @override
  void initState() {
    super.initState();

    creditsFuture = TmdbService.getMovieCredits(
      widget.movie.id,
      isTvShow: widget.movie.category == Category.popularTvShows,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final accentColor = AppColor.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: creditsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Failed to load cast and crew',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: colorScheme.error,
                  ),
                ),
              );
            }

            if (!snapshot.hasData) {
              return Center(
                child: Text(
                  'No credits available',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }

            final cast = snapshot.data!['cast'] as List<dynamic>? ?? [];
            final crew = snapshot.data!['crew'] as List<dynamic>? ?? [];

            final totalPeople = cast.length + crew.length;

            final tabs = [
              'All ($totalPeople)',
              'Cast (${cast.length})',
              'Crew (${crew.length})',
            ];

            return Column(
              children: [
                // ---------- HEADER ----------
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            shape: BoxShape.circle,
                            border: Border.all(color: colorScheme.outline),
                          ),
                          child: Icon(
                            Icons.arrow_back,
                            size: 20,
                            color: colorScheme.surface,
                          ),
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Full Cast & Crew',
                              style: textTheme.titleLarge?.copyWith(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: colorScheme.surface,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              widget.movie.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 16,
                                color: colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Divider(
                  height: 1,
                  color: colorScheme.outline.withValues(alpha: 0.5),
                ),

                // ---------- TABS ----------
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outline),
                    ),
                    child: Row(
                      children: List.generate(tabs.length, (i) {
                        final isSelected = selectedTab == i;

                        return Expanded(
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                setState(() {
                                  selectedTab = i;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 11,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColor.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    tabs[i],
                                    style: textTheme.labelLarge?.copyWith(
                                      fontSize: 16,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.w500,
                                      color: isSelected
                                          ? colorScheme.onPrimary
                                          : colorScheme.onSurface,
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
                ),

                // ---------- CAST AND CREW LIST ----------
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---------- CAST ----------
                        if (selectedTab != 2) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Cast',
                                style: textTheme.titleLarge?.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),

                              Text(
                                '${cast.length}',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 16,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          ...cast.map((c) {
                            final profilePath = c['profile_path'];

                            final profileUrl = profilePath != null
                                ? 'https://image.tmdb.org/t/p/w185$profilePath'
                                : null;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: colorScheme.outline.withValues(
                                    alpha: 0.5,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor:
                                        colorScheme.surfaceContainerHighest,
                                    backgroundImage: profileUrl != null
                                        ? NetworkImage(profileUrl)
                                        : null,
                                    child: profileUrl == null
                                        ? Icon(
                                            Icons.person,
                                            color: colorScheme.onSurfaceVariant,
                                            size: 22,
                                          )
                                        : null,
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c['name'] ?? 'Unknown',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: colorScheme.surface,
                                              ),
                                        ),

                                        const SizedBox(height: 3),

                                        Text(
                                          'as ${c['character'] ?? 'Unknown'}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall?.copyWith(
                                            fontSize: 14,
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  GestureDetector(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ActorDetail(personId: c['id']),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.chevron_right,
                                      color: colorScheme.onSurfaceVariant,
                                      size: 26,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                          const SizedBox(height: 22),
                        ],

                        // ---------- CREW ----------
                        if (selectedTab != 1) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Crew & Direction',
                                style: textTheme.titleLarge?.copyWith(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onSurface,
                                ),
                              ),

                              Text(
                                '${crew.length}',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 16,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          ...crew.map((c) {
                            final profilePath = c['profile_path'];

                            final profileUrl = profilePath != null
                                ? 'https://image.tmdb.org/t/p/w185$profilePath'
                                : null;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(context)
                                    .scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: colorScheme.outline),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color:
                                          colorScheme.surfaceContainerHighest,
                                      shape: BoxShape.circle,
                                      image: profileUrl != null
                                          ? DecorationImage(
                                              image: NetworkImage(profileUrl),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: profileUrl == null
                                        ? Icon(
                                            Icons.movie_creation_outlined,
                                            color: accentColor,
                                            size: 23,
                                          )
                                        : null,
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          c['name'] ?? 'Unknown',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold,
                                                color: colorScheme.surface,
                                              ),
                                        ),

                                        const SizedBox(height: 3),

                                        Text(
                                          c['job'] ?? 'Unknown',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.bodySmall?.copyWith(
                                            fontSize: 14,
                                            color: colorScheme.onSurface,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColor.lightBorder,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      c['department'] ?? 'Other',
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.darkText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
