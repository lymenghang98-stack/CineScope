import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/providers/home_provider.dart';
import 'package:cinescope_movie_app/features/providers/auth_provider.dart';

import 'package:cinescope_movie_app/core/utils/genre_utils.dart';
import 'package:cinescope_movie_app/features/screens/movie_detail_screen.dart';
import 'package:cinescope_movie_app/features/screens/notification_screen.dart';
import 'package:cinescope_movie_app/features/screens/search_screen.dart';

import 'package:cinescope_movie_app/features/screens/widgets/home/coming_soon_movie_card.dart';
import 'package:cinescope_movie_app/features/screens/widgets/home/treding_movies_card.dart';
import 'package:cinescope_movie_app/features/screens/widgets/home/popular_movies_card.dart';
import 'package:cinescope_movie_app/features/screens/widgets/home/popular_tv_shows_card.dart';
import 'package:cinescope_movie_app/features/screens/widgets/home/recommended_movies_card.dart';
import 'package:cinescope_movie_app/features/screens/widgets/home/top_rated_card.dart';
import 'package:cinescope_movie_app/features/screens/widgets/see_all/see_all_screen.dart';

import 'package:flutter/material.dart' hide Badge;

import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:badges/badges.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController pageController = PageController(viewportFraction: 1);

  int currentPage = 0;

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void _nextPage(int pageCount) {
    if (pageCount <= 1) return;

    if (currentPage >= pageCount - 1) {
      pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage(int pageCount) {
    if (pageCount <= 1) return;

    if (currentPage <= 0) {
      pageController.animateToPage(
        pageCount - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final homeProvider = Provider.of<HomeProvider>(context);

    final authProvider = context.watch<AuthProvider>();

    final sliderMovies = homeProvider.popularMovies.take(3).toList();

    final popularMovies = homeProvider.popularMovies;
    final trendingMovies = homeProvider.trendingMovies;
    final topRatedMovies = homeProvider.topRatedMovies;
    final comingSoonMovies = homeProvider.comingSoonMovies;
    final popularTvShows = homeProvider.popularTvShows;
    final recommendedMovies = homeProvider.recommendedMovies;

    final sliderCount = sliderMovies.length;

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
              child: const CircleAvatar(radius: 28, child: Icon(Icons.person)),
            ),

            const SizedBox(width: 15),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to CineScope',
                  style: Theme.of(context).textTheme.bodyLarge!
                      .copyWith(color: Colors.grey.withValues(alpha: 1)),
                ),

                Text(
                  authProvider.isLoading ? 'Loading...' : authProvider.username,
                  style: Theme.of(context).textTheme.titleLarge!
                      .copyWith(color: Theme.of(context).colorScheme.onSurface),
                ),
              ],
            ),
          ],
        ),

        actionsPadding: const EdgeInsets.symmetric(horizontal: 16),

        actions: [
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
              radius: 24,
              child: IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SearchScreen()),
                  );
                },
                icon: Icon(
                  Icons.search,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          ),

          const SizedBox(width: 10),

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
              radius: 24,
              child: Badge(
                badgeAnimation: BadgeAnimation.fade(
                  animationDuration: const Duration(seconds: 3),
                  toAnimate: true,
                  loopAnimation: false,
                ),

                badgeStyle: BadgeStyle(badgeColor: AppColor.primary),

                position: BadgePosition.topEnd(top: 12, end: 12),

                child: IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => NotificationScreen()),
                    );
                  },
                  icon: Icon(
                    Icons.notifications_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          const Divider(color: Color.fromARGB(62, 158, 158, 158), height: 1),

          const SizedBox(height: 10),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),

              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (homeProvider.isLoading)
                      const Center(child: CircularProgressIndicator())
                    else if (homeProvider.errorMessage != null)
                      Center(child: Text(homeProvider.errorMessage!))
                    else if (sliderMovies.isEmpty)
                      const Center(child: Text('No movies available'))
                    else ...[
                      SizedBox(
                        height: 300,

                        child: PageView.builder(
                          controller: pageController,
                          itemCount: sliderCount,

                          onPageChanged: (index) {
                            setState(() {
                              currentPage = index;
                            });
                          },

                          itemBuilder: (context, index) {
                            final movie = sliderMovies[index];

                            final year = homeProvider.getMovieYear(
                              movie.releaseDate,
                            );

                            final genres = GenreUtils.getGenres(movie.genreIds);

                            final rating = movie.voteAverage > 0
                                ? movie.voteAverage.toStringAsFixed(1)
                                : 'N/A';

                            return Container(
                              width: double.infinity,

                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: AppColor.border,
                                  width: 1.5,
                                ),

                                borderRadius: BorderRadius.circular(24),

                                image: movie.backdropPath != null
                                    ? DecorationImage(
                                        image: NetworkImage(
                                          'https://image.tmdb.org/t/p/w780${movie.backdropPath}',
                                        ),
                                        fit: BoxFit.cover,

                                        colorFilter: ColorFilter.mode(
                                          Colors.black.withValues(alpha: 0.5),
                                          BlendMode.darken,
                                        ),
                                      )
                                    : null,
                              ),

                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color.fromARGB(66, 0, 0, 0),
                                  borderRadius: BorderRadius.circular(24),
                                ),

                                child: Padding(
                                  padding: const EdgeInsets.all(20),

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    children: [
                                      const Spacer(),

                                      Row(
                                        children: [
                                          Container(
                                            width: 60,
                                            height: 30,

                                            decoration: BoxDecoration(
                                              color: AppColor.rating,
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),

                                            child: Center(
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,

                                                children: [
                                                  Icon(
                                                    Icons.star,
                                                    color: AppColor.darkText,
                                                    size: 16,
                                                  ),

                                                  const SizedBox(width: 5),

                                                  Text(
                                                    rating,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleLarge!
                                                        .copyWith(
                                                          color:
                                                              AppColor.darkText,
                                                          fontSize: 16,
                                                          letterSpacing: 1,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width: 10),

                                          Text(
                                            year,
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelLarge!
                                                .copyWith(
                                                  color: Colors.white70,
                                                  fontSize: 15,
                                                ),
                                          ),

                                          const SizedBox(width: 10),

                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),

                                            decoration: BoxDecoration(
                                              color: AppColor.cardColor,

                                              border: Border.all(
                                                color: AppColor.border,
                                              ),

                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),

                                            child: Text(
                                              genres.isNotEmpty
                                                  ? genres
                                                  : 'Unknown',

                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge!
                                                  .copyWith(
                                                    color: Colors.white,
                                                    fontSize: 15,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 10),

                                      Text(
                                        movie.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,

                                        style: Theme.of(context)
                                            .textTheme
                                            .displayLarge!
                                            .copyWith(color: Colors.white),
                                      ),

                                      const SizedBox(height: 10),

                                      Text(
                                        movie.overview,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,

                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium!
                                            .copyWith(color: Colors.white70),
                                      ),

                                      const SizedBox(height: 15),

                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,

                                        children: [
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) =>
                                                      MovieDetailScreen(
                                                        movie: movie,
                                                      ),
                                                ),
                                              );
                                            },

                                            style: ButtonStyle(
                                              backgroundColor:
                                                  WidgetStatePropertyAll(
                                                    AppColor.primary,
                                                  ),

                                              shape: WidgetStatePropertyAll(
                                                RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                              ),
                                            ),

                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 15,
                                                  ),

                                              child: Text(
                                                'View Details',

                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleLarge!
                                                    .copyWith(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                    ),
                                              ),
                                            ),
                                          ),

                                          ElevatedButton.icon(
                                            onPressed: () {},

                                            style: ButtonStyle(
                                              side: WidgetStatePropertyAll(
                                                BorderSide(
                                                  color: AppColor.background,
                                                ),
                                              ),

                                              backgroundColor:
                                                  const WidgetStatePropertyAll(
                                                    Color.fromARGB(
                                                      24,
                                                      250,
                                                      250,
                                                      250,
                                                    ),
                                                  ),

                                              shape: WidgetStatePropertyAll(
                                                RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(16),
                                                ),
                                              ),
                                            ),

                                            icon: const Icon(
                                              Icons.play_arrow,
                                              size: 20,
                                              color: AppColor.background,
                                            ),

                                            label: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 15,
                                                  ),

                                              child: Text(
                                                'Watch Trailers',

                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleLarge!
                                                    .copyWith(
                                                      color: AppColor.lightText,
                                                      fontSize: 18,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 15),

                      // SLIDER INDICATOR AND ARROWS
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),

                            child: SmoothPageIndicator(
                              controller: pageController,
                              count: sliderCount,

                              effect: const ExpandingDotsEffect(
                                dotHeight: 8,
                                dotWidth: 8,
                                spacing: 8,
                              ),
                            ),
                          ),

                          Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: AppColor.border,
                                radius: 20,

                                child: IconButton(
                                  onPressed: () {
                                    _previousPage(sliderCount);
                                  },

                                  icon: Icon(
                                    Icons.arrow_back_ios_new,
                                    color: AppColor.primary,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 10),

                              CircleAvatar(
                                backgroundColor: AppColor.border,
                                radius: 20,

                                child: IconButton(
                                  onPressed: () {
                                    _nextPage(sliderCount);
                                  },

                                  icon: Icon(
                                    Icons.arrow_forward_ios,
                                    color: AppColor.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],

                    // TRENDING MOVIES
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Text(
                          'Trending Movies',

                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 28,
                              ),
                        ),

                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => SeeAllScreen()),
                          ),

                          child: Row(
                            children: [
                              Text(
                                'See All',

                                style: Theme.of(context).textTheme.titleMedium!
                                    .copyWith(color: AppColor.primary),
                              ),

                              const SizedBox(width: 5),

                              Icon(
                                Icons.arrow_forward_ios,
                                color: AppColor.primary,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 280,

                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),

                        scrollDirection: Axis.horizontal,

                        itemCount: trendingMovies.length > 5
                            ? 5
                            : trendingMovies.length,

                        itemBuilder: (context, index) {
                          final movies = trendingMovies[index];

                          final year = homeProvider.getMovieYear(
                            movies.releaseDate,
                          );

                          final rating = movies.voteAverage > 0
                              ? movies.voteAverage.toStringAsFixed(1)
                              : 'N/A';

                          return TredingMoviesCard(
                            movie: movies,
                            year: year,
                            rating: rating,
                          );
                        },
                      ),
                    ),

                    // POPULAR MOVIES
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Text(
                          'Popular Movies',

                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 28,
                              ),
                        ),

                        Row(
                          children: [
                            Text(
                              'See All',

                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(color: AppColor.primary),
                            ),

                            const SizedBox(width: 5),

                            Icon(
                              Icons.arrow_forward_ios,
                              color: AppColor.primary,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 280,

                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),

                        scrollDirection: Axis.horizontal,

                        itemCount: popularMovies.length > 5
                            ? 5
                            : popularMovies.length,

                        itemBuilder: (context, index) {
                          final movies = popularMovies[index];

                          final year = homeProvider.getMovieYear(
                            movies.releaseDate,
                          );

                          final rating = movies.voteAverage > 0
                              ? movies.voteAverage.toStringAsFixed(1)
                              : 'N/A';

                          return PopularMoviesCard(
                            movie: movies,
                            year: year,
                            rating: rating,
                          );
                        },
                      ),
                    ),

                    // TOP RATED
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Text(
                          'Top Rated',

                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 28,
                              ),
                        ),

                        Row(
                          children: [
                            Text(
                              'See All',

                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(color: AppColor.primary),
                            ),

                            const SizedBox(width: 5),

                            Icon(
                              Icons.arrow_forward_ios,
                              color: AppColor.primary,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 280,

                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),

                        scrollDirection: Axis.horizontal,

                        itemCount: topRatedMovies.length > 5
                            ? 5
                            : topRatedMovies.length,

                        itemBuilder: (context, index) {
                          final movies = topRatedMovies[index];

                          final year = homeProvider.getMovieYear(
                            movies.releaseDate,
                          );

                          final rating = movies.voteAverage > 0
                              ? movies.voteAverage.toStringAsFixed(1)
                              : 'N/A';

                          return TopRatedCard(
                            movie: movies,
                            year: year,
                            rating: rating,
                          );
                        },
                      ),
                    ),

                    // COMING SOON
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Text(
                          'Coming Soon',

                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 28,
                              ),
                        ),

                        Row(
                          children: [
                            Text(
                              'See All',

                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(color: AppColor.primary),
                            ),

                            const SizedBox(width: 5),

                            Icon(
                              Icons.arrow_forward_ios,
                              color: AppColor.primary,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 280,

                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),

                        scrollDirection: Axis.horizontal,

                        itemCount: comingSoonMovies.length > 5
                            ? 5
                            : comingSoonMovies.length,

                        itemBuilder: (context, index) {
                          final movies = comingSoonMovies[index];

                          final year = homeProvider.getMovieYear(
                            movies.releaseDate,
                          );

                          final rating = movies.voteAverage > 0
                              ? movies.voteAverage.toStringAsFixed(1)
                              : 'N/A';

                          return ComingSoonMovieCard(
                            movie: movies,
                            year: year,
                            rating: rating,
                          );
                        },
                      ),
                    ),

                    // POPULAR TV SHOWS
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Text(
                          'Popular TV Shows',

                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 28,
                              ),
                        ),

                        Row(
                          children: [
                            Text(
                              'See All',

                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(color: AppColor.primary),
                            ),

                            const SizedBox(width: 5),

                            Icon(
                              Icons.arrow_forward_ios,
                              color: AppColor.primary,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 280,

                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),

                        scrollDirection: Axis.horizontal,

                        itemCount: popularTvShows.length > 5
                            ? 5
                            : popularTvShows.length,

                        itemBuilder: (context, index) {
                          final movies = popularTvShows[index];

                          final year = homeProvider.getMovieYear(
                            movies.releaseDate,
                          );

                          final rating = movies.voteAverage > 0
                              ? movies.voteAverage.toStringAsFixed(1)
                              : 'N/A';

                          return PopularTvShowsCard(
                            movie: movies,
                            year: year,
                            rating: rating,
                          );
                        },
                      ),
                    ),

                    // RECOMMENDED MOVIES
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,

                      children: [
                        Text(
                          'Recommended for You',

                          style: Theme.of(context).textTheme.headlineLarge!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 28,
                              ),
                        ),

                        Row(
                          children: [
                            Text(
                              'See All',

                              style: Theme.of(context).textTheme.titleMedium!
                                  .copyWith(color: AppColor.primary),
                            ),

                            const SizedBox(width: 5),

                            Icon(
                              Icons.arrow_forward_ios,
                              color: AppColor.primary,
                              size: 16,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      height: 280,

                      child: ListView.separated(
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 10),

                        scrollDirection: Axis.horizontal,

                        itemCount: recommendedMovies.length > 5
                            ? 5
                            : recommendedMovies.length,

                        itemBuilder: (context, index) {
                          final movies = recommendedMovies[index];

                          final year = homeProvider.getMovieYear(
                            movies.releaseDate,
                          );

                          final rating = movies.voteAverage > 0
                              ? movies.voteAverage.toStringAsFixed(1)
                              : 'N/A';

                          return RecommendedMoviesCard(
                            movie: movies,
                            year: year,
                            rating: rating,
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
