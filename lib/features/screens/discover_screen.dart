import 'package:cinescope_movie_app/core/utils/genre_utils.dart';
import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/providers/home_provider.dart';
import 'package:cinescope_movie_app/features/screens/widgets/discover_card/discover_card.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  bool isSelected = true;

  String? selectedGenre;

  @override
  Widget build(BuildContext context) {
    final HomeProvider homeProvider = Provider.of<HomeProvider>(context);

    // Get genres depending on Movies or TV Shows.
    final genreMap = isSelected ? GenreUtils.movieGenres : GenreUtils.tvGenres;

    final genres = genreMap.values.toList();

    // Get movies or TV shows.
    final movies = isSelected
        ? homeProvider.popularMovies
        : homeProvider.popularTvShows;

    // Get selected genre ID.
    final selectedGenreId = genreMap.entries
        .where((entry) => entry.value == selectedGenre)
        .map((entry) => entry.key)
        .firstOrNull;

    // Filter movies or TV shows.
    final filteredMovies = selectedGenreId == null
        ? movies
        : movies
              .where((movie) => movie.genreIds.contains(selectedGenreId))
              .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsGeometry.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: .start,
              children: [
                Row(
                  mainAxisAlignment: .spaceBetween,
                  children: [
                    Text(
                      'Discover',
                      style: Theme.of(context).textTheme.displayLarge!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: () {},
                      style: ButtonStyle(
                        padding: WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                        backgroundColor: WidgetStatePropertyAll(
                          Theme.of(context).colorScheme.onSurface,
                        ),

                        side: WidgetStatePropertyAll(
                          BorderSide(
                            color: const Color.fromARGB(48, 158, 158, 158),
                            width: 1,
                          ),
                        ),
                      ),
                      icon: Icon(
                        Icons.tune,
                        color: Theme.of(context).colorScheme.surface,
                        size: 22,
                      ),

                      label: Text(
                        'Filters',
                        style: Theme.of(context).textTheme.headlineLarge!
                            .copyWith(
                              color: Theme.of(context).colorScheme.surface,
                              fontSize: 18,

                              letterSpacing: 0.5,
                            ),
                      ),
                    ),
                  ],
                ),

                Text(
                  "Find something you'll love. ",
                  style: Theme.of(context).textTheme.headlineMedium!
                      .copyWith(color: Colors.grey),
                ),

                SizedBox(height: 20),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadiusGeometry.circular(24),
                  ),
                  color: const Color.fromARGB(19, 170, 168, 168),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              isSelected = true;
                              selectedGenre = null;
                            });
                          },
                          child: Container(
                            height: 60,
                            width: 190,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: isSelected
                                  ? AppColor.primary
                                  : Colors.transparent,
                            ),
                            child: Center(
                              child: Text(
                                'Movies',
                                style: Theme.of(context).textTheme.titleLarge!
                                    .copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColor.primary,
                                    ),
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              isSelected = false;
                              selectedGenre = null;
                            });
                          },
                          child: Container(
                            height: 60,
                            width: 190,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: isSelected
                                  ? Colors.transparent
                                  : AppColor.primary,
                            ),
                            child: Center(
                              child: Text(
                                'TV Shows',
                                style: Theme.of(context).textTheme.titleLarge!
                                    .copyWith(
                                      color: isSelected
                                          ? AppColor.primary
                                          : Colors.white,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 15),
                SizedBox(
                  height: 40,
                  child: ListView.separated(
                    separatorBuilder: (context, index) => SizedBox(width: 10),

                    scrollDirection: .horizontal,

                    itemCount: genres.length,
                    itemBuilder: (context, index) {
                      final genre = genres[index];

                      return ElevatedButton(
                        onPressed: () {
                          setState(() {
                            selectedGenre = selectedGenre == genre
                                ? null
                                : genre;
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: selectedGenre == genre
                              ? AppColor.primary
                              : const Color.fromARGB(69, 158, 158, 158),

                          side: BorderSide(color: AppColor.primary),

                          foregroundColor: selectedGenre == genre
                              ? AppColor.lightText
                              : AppColor.primary,

                          elevation: 0,
                        ),
                        child: Text(genre.toString()),
                      );
                    },
                  ),
                ),

                SizedBox(height: 15),
                GridView.builder(
                  shrinkWrap: true,

                  physics: NeverScrollableScrollPhysics(),

                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 5,

                    mainAxisExtent: 300,
                    mainAxisSpacing: 5,
                  ),

                  itemCount: filteredMovies.length,

                  itemBuilder: (context, index) {
                    final movies = filteredMovies[index];

                    final year = homeProvider.getMovieYear(movies.releaseDate);

                    return DiscoverCard(
                      movie: movies,
                      year: year,
                      mediaType: isSelected ? 'movie' : 'tv',
                      rating: movies.voteAverage.toStringAsFixed(1),
                    );
                  },
                ),

                SizedBox(height: 20),

                Consumer<HomeProvider>(
                  builder: (context, provider, child) {
                    final hasMore = provider.hasMoreTitles(
                      isMovies: isSelected,
                    );

                    return SizedBox(
                      width: double.infinity,
                      height: 70,
                      child: ElevatedButton(
                        onPressed: provider.isLoadingMore || !hasMore
                            ? null
                            : () {
                                provider.loadMoreTitles(isMovies: isSelected);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(
                            48,
                            158,
                            158,
                            158,
                          ),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: provider.isLoadingMore
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                hasMore ? 'Load More Titles' : 'No More Titles',
                                style: Theme.of(context).textTheme.titleLarge!
                                    .copyWith(color: AppColor.lightText),
                              ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
