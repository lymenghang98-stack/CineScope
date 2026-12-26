import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:cinescope_movie_app/features/screens/movie_detail_screen.dart';
import 'package:cinescope_movie_app/features/screens/widgets/favorite_icon_button.dart';

import 'package:flutter/material.dart';

class SeeAllMovieCard extends StatelessWidget {
  const SeeAllMovieCard({
    super.key,
    required this.movie,
    required this.year,
    required this.rating,
    required this.genre,
  });

  final MovieModel movie;
  final String year;
  final String rating;
  final String genre;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Container(
        width: 170,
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
                  borderRadius: BorderRadius.only(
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
                  height: 220,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(66, 0, 0, 0),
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
                            color: Color.fromARGB(209, 0, 0, 0),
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

                        FavoriteIconButton(movie: movie, mediaType: 'movie'),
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
                      overflow: TextOverflow.ellipsis,
                      movie.title,
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                    Text(
                      overflow: .ellipsis,
                      '$year - $genre',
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
