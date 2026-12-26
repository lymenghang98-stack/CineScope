import 'package:cinescope_movie_app/core/utils/genre_utils.dart';
import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/movies/models/movie_model.dart';
import 'package:cinescope_movie_app/features/providers/home_provider.dart';
import 'package:cinescope_movie_app/features/screens/widgets/see_all/see_all_movie_card.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SeeAllScreen extends StatefulWidget {
  const SeeAllScreen({super.key});

  @override
  State<SeeAllScreen> createState() => _SeeAllScreenState();
}

class _SeeAllScreenState extends State<SeeAllScreen> {
  int selectedCategoryIndex = 0;

  @override
  Widget build(BuildContext context) {
    final HomeProvider homeProvider = Provider.of<HomeProvider>(context);

    final selectedCategory = Category.values[selectedCategoryIndex];

    final filtersMovie = homeProvider.filterMovies(selectedCategory);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        toolbarHeight: 70,

        backgroundColor: Theme.of(context).scaffoldBackgroundColor,

        automaticallyImplyLeading: false,

        title: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: 1.5,
                ),
              ),
              child: CircleAvatar(
                backgroundColor: const Color.fromARGB(47, 117, 117, 117),
                radius: 28,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(
                    Icons.arrow_back,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),

            SizedBox(width: 20),
            Text(
              selectedCategory.displayName,
              style: Theme.of(context).textTheme.displayLarge!.copyWith(
                color: Theme.of(context).colorScheme.surface,
                fontSize: 28,
              ),
            ),
          ],
        ),

        actionsPadding: EdgeInsets.symmetric(horizontal: 16),
        actions: [
          Text(
            '${filtersMovie.length} titles',
            style: Theme.of(context).textTheme.titleLarge!.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 10),

          Divider(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
            height: 1,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsetsGeometry.all(16),

              child: Column(
                children: [
                  SizedBox(
                    height: 45,
                    child: ListView.separated(
                      separatorBuilder: (context, index) => SizedBox(width: 10),

                      scrollDirection: .horizontal,

                      itemCount: Category.values.length,
                      itemBuilder: (context, index) {
                        final categories = Category.values[index];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedCategoryIndex = index;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: selectedCategoryIndex == index
                                  ? AppColor.primary
                                  : const Color.fromARGB(62, 158, 158, 158),
                              borderRadius: BorderRadius.circular(9999),

                              border: selectedCategoryIndex == index
                                  ? null
                                  : Border.all(
                                      color: AppColor.primary,
                                      width: 2,
                                    ),
                            ),
                            child: Center(
                              child: Text(
                                categories.displayName,
                                style: selectedCategoryIndex == index
                                    ? Theme.of(context).textTheme.titleLarge!
                                          .copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onPrimary,
                                            letterSpacing: 0.5,
                                          )
                                    : Theme.of(context).textTheme.titleLarge!
                                          .copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface,
                                            letterSpacing: 0.5,
                                          ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // See all Movies Card
                  SizedBox(height: 20),
                  GridView.builder(
                    shrinkWrap: true,

                    physics: NeverScrollableScrollPhysics(),

                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 5,

                      mainAxisExtent: 300,
                      mainAxisSpacing: 5,
                    ),

                    itemCount: filtersMovie.length,

                    itemBuilder: (context, index) {
                      final movies = filtersMovie[index];

                      final year = homeProvider.getMovieYear(
                        movies.releaseDate,
                      );

                      final rating = movies.voteAverage > 0
                          ? movies.voteAverage.toStringAsFixed(1)
                          : 'N/A';

                      final genre = GenreUtils.getGenres(movies.genreIds);

                      return SeeAllMovieCard(
                        movie: movies,
                        year: year,
                        rating: rating,
                        genre: genre,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
