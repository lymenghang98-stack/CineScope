import 'package:cinescope_movie_app/features/constants/themes/app_theme.dart';
import 'package:cinescope_movie_app/features/notification/providers/notification_provider.dart';
import 'package:cinescope_movie_app/features/providers/auth_provider.dart';
import 'package:cinescope_movie_app/features/providers/favorite_provider.dart';
import 'package:cinescope_movie_app/features/providers/home_provider.dart';
import 'package:cinescope_movie_app/features/providers/theme_provider.dart';
import 'package:cinescope_movie_app/features/providers/watchlist_provider.dart';
import 'package:cinescope_movie_app/features/screens/splash_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await dotenv.load(fileName: '.env');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) => HomeProvider()
            ..fetchPopularMovies()
            ..fetchTrendingMovies()
            ..fetchTopRatedMovies()
            ..fetchComingSoonMovies()
            ..fetchPopularTvShows()
            ..fetchRecommendedMovies(155),
        ),
        ChangeNotifierProvider(create: (_) => FavoriteProvider()),
        ChangeNotifierProvider(
          create: (_) => WatchlistProvider()..loadWatchlist(),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider()..loadNotifications(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
