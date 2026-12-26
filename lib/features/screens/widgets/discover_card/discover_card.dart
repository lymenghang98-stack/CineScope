import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:cinescope_movie_app/features/providers/favorite_provider.dart';
import 'package:cinescope_movie_app/features/screens/movie_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DiscoverCard extends StatelessWidget {
  const DiscoverCard({
    super.key,
    required this.movie,
    required this.year,
    required this.rating,
    required this.mediaType,
  });

  final MovieModel movie;
  final String year;
  final String rating;
  final String mediaType;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: 220,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border.all(
            color: Theme.of(context).colorScheme.outline,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(10),
                    topRight: Radius.circular(10),
                  ),
                  image: movie.backdropPath != null
                      ? DecorationImage(
                          image: NetworkImage(
                            'https://image.tmdb.org/t/p/w780${movie.backdropPath}',
                          ),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: Container(
                  height: 170,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(66, 0, 0, 0),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      crossAxisAlignment: .start,
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Container(
                          width: 60,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(209, 0, 0, 0),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisAlignment: .center,
                            children: [
                              Icon(
                                Icons.star,
                                color: AppColor.rating,
                                size: 16,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                rating,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall!
                                    .copyWith(color: AppColor.rating),
                              ),
                            ],
                          ),
                        ),

                        // Favorite button
                        Consumer<FavoriteProvider>(
                          builder: (context, favoriteProvider, child) {
                            final isFavorite = favoriteProvider.isFavorite(
                              movie.id,
                              mediaType,
                            );

                            return CircleAvatar(
                              backgroundColor: const Color.fromARGB(
                                183,
                                0,
                                0,
                                0,
                              ),
                              child: IconButton(
                                onPressed: () async {
                                  if (isFavorite) {
                                    await context
                                        .read<FavoriteProvider>()
                                        .removeFavorite(
                                          movie.id,
                                          mediaType: mediaType,
                                        );
                                  } else {
                                    await context
                                        .read<FavoriteProvider>()
                                        .addFavorite(
                                          movie,
                                          mediaType: mediaType,
                                        );
                                  }
                                },
                                icon: Icon(
                                  isFavorite
                                      ? Icons.favorite
                                      : Icons.favorite_border,
                                  color: isFavorite
                                      ? Colors.red
                                      : AppColor.background,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      movie.title,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),

                    Text(
                      year,
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
