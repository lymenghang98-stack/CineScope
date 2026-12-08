import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/screens/discover_screen.dart';
import 'package:cinescope_movie_app/features/screens/favorite_screen.dart';
import 'package:cinescope_movie_app/features/screens/home_screen.dart';
import 'package:cinescope_movie_app/features/screens/profile_screen.dart';
import 'package:cinescope_movie_app/features/screens/search_screen.dart';

import 'package:flutter/material.dart';

class BottomNavScreen extends StatefulWidget {
  const BottomNavScreen({super.key});

  @override
  State<BottomNavScreen> createState() => _BottomNavScreenState();
}

class _BottomNavScreenState extends State<BottomNavScreen> {
  int index = 0;

  final List<Widget> _page = [
    const HomeScreen(),
    DiscoverScreen(),
    SearchScreen(),
    FavoriteScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _page[index],

      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColor.primary,

        onTap: (value) {
          setState(() {
            index = value;
          });
        },

        currentIndex: index,

        elevation: 0,

        type: BottomNavigationBarType.fixed,

        selectedItemColor: AppColor.background,
        selectedFontSize: 16,
        selectedIconTheme: const IconThemeData(size: 26),

        unselectedItemColor: const Color.fromARGB(146, 248, 249, 252),
        unselectedFontSize: 16,
        unselectedIconTheme: const IconThemeData(size: 26),

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            label: 'Search',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            label: 'Favorite',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
