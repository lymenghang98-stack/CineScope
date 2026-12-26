import 'package:flutter/material.dart';

import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/core/network/tmdb_service.dart';

class ActorDetail extends StatefulWidget {
  final int personId;

  const ActorDetail({super.key, required this.personId});

  @override
  State<ActorDetail> createState() => _ActorDetailState();
}

class _ActorDetailState extends State<ActorDetail> {
  int selectedTab = 0;
  bool showFullBiography = false;

  late Future<Map<String, dynamic>> actorFuture;

  @override
  void initState() {
    super.initState();
    actorFuture = _loadActorData();
  }

  // Fetch actor details and credits.
  Future<Map<String, dynamic>> _loadActorData() async {
    final results = await Future.wait([
      TmdbService.getPersonDetails(widget.personId),
      TmdbService.getPersonCombinedCredits(widget.personId),
    ]);

    return {'details': results[0], 'credits': results[1]};
  }

  // Get image URL.
  String? _getImageUrl(dynamic path, {String size = 'w185'}) {
    if (path == null || path.toString().isEmpty) {
      return null;
    }

    return 'https://image.tmdb.org/t/p/$size$path';
  }

  // Get release year.
  String _getYear(dynamic date) {
    if (date == null || date.toString().isEmpty) {
      return 'Unknown';
    }

    final dateString = date.toString();

    if (dateString.length >= 4) {
      return dateString.substring(0, 4);
    }

    return 'Unknown';
  }

  // Get movie or TV show title.
  String _getTitle(Map<String, dynamic> item) {
    return item['title'] ?? item['name'] ?? 'Unknown';
  }

  // Get release date based on media type.
  String _getReleaseDate(Map<String, dynamic> item) {
    return item['release_date'] ?? item['first_air_date'] ?? '';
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
          future: actorFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  'Failed to load actor information',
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
                  'No actor information available',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              );
            }

            final details = snapshot.data!['details'] as Map<String, dynamic>;

            final credits = snapshot.data!['credits'] as Map<String, dynamic>;

            final allCredits = credits['cast'] as List<dynamic>? ?? [];

            // Separate movies and TV shows.
            final movies = allCredits
                .where((item) => item['media_type'] == 'movie')
                .toList();

            final tvShows = allCredits
                .where((item) => item['media_type'] == 'tv')
                .toList();

            // Sort by popularity.
            movies.sort((a, b) {
              final popularityA = (a['popularity'] as num?) ?? 0;
              final popularityB = (b['popularity'] as num?) ?? 0;

              return popularityB.compareTo(popularityA);
            });

            tvShows.sort((a, b) {
              final popularityA = (a['popularity'] as num?) ?? 0;
              final popularityB = (b['popularity'] as num?) ?? 0;

              return popularityB.compareTo(popularityA);
            });

            // Known For: top two popular credits.
            final knownFor = [...allCredits]
              ..sort((a, b) {
                final popularityA = (a['popularity'] as num?) ?? 0;
                final popularityB = (b['popularity'] as num?) ?? 0;

                return popularityB.compareTo(popularityA);
              });

            final knownForItems = knownFor.take(2).toList();

            final filmography = selectedTab == 0 ? movies : tvShows;

            final profileUrl = _getImageUrl(
              details['profile_path'],
              size: 'w185',
            );

            final actorName = details['name'] ?? 'Unknown';
            final birthday = details['birthday'] ?? 'Unknown';
            final placeOfBirth = details['place_of_birth'] ?? 'Unknown';
            final biography = details['biography'] ?? 'No biography available.';
            final department = details['known_for_department'] ?? 'Acting';

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---------- HEADER ----------
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(12),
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

                        Text(
                          'Actor Profile',
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.surface,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Divider(
                    height: 1,
                    color: colorScheme.outline.withValues(alpha: 0.5),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---------- PROFILE ----------
                        Row(
                          children: [
                            Container(
                              width: 96,
                              height: 96,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: colorScheme.surfaceContainerHighest,
                                border: Border.all(
                                  color: accentColor,
                                  width: 2,
                                ),
                                image: profileUrl != null
                                    ? DecorationImage(
                                        image: NetworkImage(profileUrl),
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: profileUrl == null
                                  ? Icon(
                                      Icons.person,
                                      size: 42,
                                      color: colorScheme.onSurfaceVariant,
                                    )
                                  : null,
                            ),

                            const SizedBox(width: 14),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colorScheme.primaryContainer,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      department,
                                      style: textTheme.labelSmall?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: colorScheme.onPrimaryContainer,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  Text(
                                    actorName,
                                    style: textTheme.titleLarge?.copyWith(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.surface,
                                    ),
                                  ),

                                  const SizedBox(height: 5),

                                  Text(
                                    'Born $birthday • $placeOfBirth',
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 14,
                                      height: 1.4,
                                      color: colorScheme.surface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 26),

                        // ---------- BIOGRAPHY ----------
                        Text(
                          'Biography',
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.surface,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          biography,
                          maxLines: showFullBiography ? null : 3,
                          overflow: showFullBiography
                              ? TextOverflow.visible
                              : TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 16,
                            height: 1.6,
                            color: colorScheme.onSurface,
                          ),
                        ),

                        if (biography.length > 150) ...[
                          const SizedBox(height: 6),

                          GestureDetector(
                            onTap: () {
                              setState(() {
                                showFullBiography = !showFullBiography;
                              });
                            },
                            child: Text(
                              showFullBiography ? 'Read Less' : 'Read More',
                              style: textTheme.labelLarge?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 26),

                        // ---------- KNOWN FOR ----------
                        Text(
                          'Known For',
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.surface,
                          ),
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          height: 240,
                          child: knownForItems.isEmpty
                              ? Center(
                                  child: Text(
                                    'No credits available',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontSize: 14,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                )
                              : ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: knownForItems.map((item) {
                                    final posterUrl = _getImageUrl(
                                      item['poster_path'],
                                      size: 'w342',
                                    );

                                    return Container(
                                      width: 150,
                                      margin: const EdgeInsets.only(right: 14),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .scaffoldBackgroundColor,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: colorScheme.outline.withValues(
                                            alpha: 0.5,
                                          ),
                                        ),
                                      ),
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
                                                    const BorderRadius.vertical(
                                                      top: Radius.circular(10),
                                                    ),
                                                image: posterUrl != null
                                                    ? DecorationImage(
                                                        image: NetworkImage(
                                                          posterUrl,
                                                        ),
                                                        fit: BoxFit.cover,
                                                      )
                                                    : null,
                                              ),
                                              child: posterUrl == null
                                                  ? Icon(
                                                      Icons.movie,
                                                      size: 30,
                                                      color: colorScheme
                                                          .onSurfaceVariant,
                                                    )
                                                  : null,
                                            ),
                                          ),

                                          Padding(
                                            padding: const EdgeInsets.all(9),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _getTitle(item),
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: textTheme.titleSmall
                                                      ?.copyWith(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color:
                                                            colorScheme.surface,
                                                      ),
                                                ),

                                                const SizedBox(height: 4),

                                                Text(
                                                  item['character'] ??
                                                      'Unknown',
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                        fontSize: 12,
                                                        color: colorScheme
                                                            .onSurface,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                        ),

                        const SizedBox(height: 26),

                        // ---------- FILMOGRAPHY ----------
                        Text(
                          'Filmography',
                          style: textTheme.titleLarge?.copyWith(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.surface,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ---------- TABS ----------
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: colorScheme.outline.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Row(
                            children: ['Movies', 'TV Shows'].asMap().entries.map((
                              entry,
                            ) {
                              final index = entry.key;
                              final title = entry.value;
                              final isSelected = selectedTab == index;

                              return Expanded(
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      setState(() {
                                        selectedTab = index;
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
                                          '$title (${index == 0 ? movies.length : tvShows.length})',
                                          style: textTheme.labelLarge?.copyWith(
                                            fontSize: 16,
                                            fontWeight: isSelected
                                                ? FontWeight.bold
                                                : FontWeight.w500,
                                            color: isSelected
                                                ? colorScheme.surface
                                                : colorScheme.onSurface,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // ---------- FILMOGRAPHY LIST ----------
                        if (filmography.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                'No ${selectedTab == 0 ? 'movies' : 'TV shows'} available',
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 14,
                                  color: colorScheme.onSurface,
                                ),
                              ),
                            ),
                          )
                        else
                          ...filmography.map((item) {
                            final posterUrl = _getImageUrl(
                              item['poster_path'],
                              size: 'w185',
                            );

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(10),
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
                                  Container(
                                    width: 52,
                                    height: 70,
                                    decoration: BoxDecoration(
                                      color:
                                          colorScheme.surfaceContainerHighest,
                                      borderRadius: BorderRadius.circular(7),
                                      image: posterUrl != null
                                          ? DecorationImage(
                                              image: NetworkImage(posterUrl),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                    ),
                                    child: posterUrl == null
                                        ? Icon(
                                            Icons.movie,
                                            size: 22,
                                            color: colorScheme.onSurfaceVariant,
                                          )
                                        : null,
                                  ),

                                  const SizedBox(width: 12),

                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _getTitle(item),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: textTheme.titleMedium
                                              ?.copyWith(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: colorScheme.surface,
                                              ),
                                        ),

                                        const SizedBox(height: 4),

                                        Text(
                                          item['character'] ?? 'Unknown role',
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

                                  Text(
                                    _getYear(_getReleaseDate(item)),
                                    style: textTheme.bodySmall?.copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
