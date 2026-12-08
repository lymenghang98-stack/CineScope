import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:cinescope_movie_app/features/providers/favorite_provider.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FavoriteIconButton extends StatelessWidget {
  const FavoriteIconButton({
    super.key,
    required this.movie,
    required this.mediaType,
  });

  final MovieModel movie;
  final String mediaType;

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoriteProvider>(
      builder: (context, favoriteProvider, child) {
        final isFavorite = favoriteProvider.isFavorite(movie.id, mediaType);

        return CircleAvatar(
          backgroundColor: const Color.fromARGB(183, 0, 0, 0),
          child: IconButton(
            onPressed: () async {
              if (isFavorite) {
                await favoriteProvider.removeFavorite(
                  movie.id,
                  mediaType: mediaType,
                );
              } else {
                await favoriteProvider.addFavorite(movie, mediaType: mediaType);
              }
            },
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : AppColor.background,
            ),
          ),
        );
      },
    );
  }
}
