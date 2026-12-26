import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/providers/auth_provider.dart';
import 'package:cinescope_movie_app/features/providers/favorite_provider.dart';
import 'package:cinescope_movie_app/features/providers/watchlist_provider.dart';

import 'package:cinescope_movie_app/features/screens/auth/login_screen.dart';
import 'package:cinescope_movie_app/features/screens/auth/register_screen.dart';
import 'package:cinescope_movie_app/features/screens/favorite_screen.dart';
import 'package:cinescope_movie_app/features/screens/setting_screen.dart';
import 'package:cinescope_movie_app/features/screens/watchlist_screen.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<FavoriteProvider>().loadFavorites();
      context.read<WatchlistProvider>().loadWatchlist();
    });
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  void _openFavorites() {
    _navigateTo(FavoriteScreen());
  }

  void _openWatchlist() {
    _navigateTo(WatchlistScreen());
  }

  void _openSettings() {
    _navigateTo(SettingScreen());
  }

  // Register account for guests
  void _openRegister() {
    _navigateTo(const RegisterScreen());
  }

  Future<void> _editProfile() async {
    final authProvider = context.read<AuthProvider>();

    if (authProvider.isGuest) {
      _showMessage('Please create an account to edit your profile.');
      return;
    }

    final nameController = TextEditingController(text: authProvider.username);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColor.cardColor,
          title: Text('Edit Profile', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: nameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              labelText: 'Name',
              labelStyle: TextStyle(color: Colors.grey),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                final newName = nameController.text.trim();

                if (newName.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Name cannot be empty.')),
                  );
                  return;
                }

                try {
                  await context.read<AuthProvider>().updateProfile(
                    name: newName,
                  );

                  if (!mounted) return;

                  Navigator.pop(dialogContext);
                  _showMessage('Profile updated successfully.');
                } catch (e) {
                  if (!mounted) return;

                  _showMessage('Unable to update profile.');
                }
              },
              child: const Text(
                'Save',
                style: TextStyle(color: AppColor.primary),
              ),
            ),
          ],
        );
      },
    );

    nameController.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _handleMenuTap(String title) {
    switch (title) {
      case 'My Favorites':
        _openFavorites();
        break;

      case 'My Watchlist':
        _openWatchlist();
        break;

      case 'Settings':
        _openSettings();
        break;

      case 'About CineScope':
        _showInformation(
          'About CineScope',
          'CineScope helps you discover movies and TV shows, '
              'explore details, and organize your favorites.',
        );
        break;

      case 'Privacy Policy':
        _showInformation(
          'Privacy Policy',
          'Your privacy matters. Add your application privacy policy here.',
        );
        break;

      case 'Terms & Conditions':
        _showInformation(
          'Terms & Conditions',
          'Add your application terms and conditions here.',
        );
        break;

      case 'Help & Support':
        _showInformation(
          'Help & Support',
          'For help and support, add your contact information here.',
        );
        break;
    }
  }

  void _showInformation(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColor.cardColor,
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: Text(message, style: const TextStyle(color: Colors.grey)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColor.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  // Logout confirmation
  void _logout() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColor.cardColor,
          title: const Text('Logout', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Are you sure you want to logout?',
            style: TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);

                try {
                  await context.read<AuthProvider>().logout();

                  if (!mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                } catch (e) {
                  if (!mounted) return;

                  _showMessage('Unable to logout. Please try again.');
                }
              },
              child: const Text(
                'Logout',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    final menu = [
      {
        'icon': Icons.favorite_border,
        'title': 'My Favorites',
        'color': AppColor.primary,
      },
      {
        'icon': Icons.bookmark_border,
        'title': 'My Watchlist',
        'color': AppColor.primary,
      },
      {'icon': Icons.settings, 'title': 'Settings', 'color': AppColor.primary},
      {
        'icon': Icons.info_outline,
        'title': 'About CineScope',
        'color': Colors.grey,
      },
      {
        'icon': Icons.shield_outlined,
        'title': 'Privacy Policy',
        'color': Colors.grey,
      },
      {
        'icon': Icons.description_outlined,
        'title': 'Terms & Conditions',
        'color': Colors.grey,
      },
      {
        'icon': Icons.help_outline,
        'title': 'Help & Support',
        'color': Colors.grey,
      },
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Consumer2<FavoriteProvider, WatchlistProvider>(
            builder: (context, favoriteProvider, watchlistProvider, child) {
              final favoriteMovies = favoriteProvider.favorites
                  .where((item) => item.mediaType == 'movie')
                  .length;

              final favoriteShows = favoriteProvider.favorites
                  .where((item) => item.mediaType == 'tv')
                  .length;

              final watchlistCount = watchlistProvider.watchlist.length;

              final stats = [
                {'count': '$favoriteMovies', 'label': 'Fav Movies'},
                {'count': '$favoriteShows', 'label': 'Fav Shows'},
                {'count': '$watchlistCount', 'label': 'Watchlist'},
              ];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // PROFILE TITLE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Profile',
                        style: Theme.of(context).textTheme.displayLarge!
                            .copyWith(
                              color: Theme.of(context).colorScheme.surface,
                            ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.cardColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white24),
                        ),
                        child: Text(
                          authProvider.isLoading
                              ? 'Loading'
                              : authProvider.isGuest
                              ? 'Guest'
                              : 'Member',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // PROFILE CARD
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white12,
                            border: Border.all(
                              color: AppColor.primary,
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            Icons.person,
                            size: 30,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                authProvider.isLoading
                                    ? 'Loading...'
                                    : authProvider.username,
                                style: Theme.of(context).textTheme.titleLarge!
                                    .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surface,
                                    ),
                              ),
                              Text(
                                authProvider.isGuest
                                    ? 'Guest Account'
                                    : authProvider.email,
                                style: Theme.of(context).textTheme.bodyLarge!
                                    .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: _editProfile,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color.fromARGB(
                                      80,
                                      158,
                                      158,
                                      158,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Edit Profile',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurface,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // STATISTICS
                  Row(
                    children: stats.map((stat) {
                      return Expanded(
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                stat['count']!,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                stat['label']!,
                                style: TextStyle(
                                  fontWeight: .bold,
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // MENU
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: Column(
                      children: [
                        ...menu.map((item) {
                          return Column(
                            children: [
                              InkWell(
                                onTap: () =>
                                    _handleMenuTap(item['title'] as String),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        item['icon'] as IconData,
                                        color: item['color'] as Color,
                                        size: 28,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          item['title'] as String,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium!
                                              .copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .surface,
                                              ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right,
                                        color: Colors.grey,
                                        size: 28,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Divider(
                                height: 2,
                                color: Theme.of(context).colorScheme.outline
                                    .withValues(alpha: 0.5),
                              ),
                            ],
                          );
                        }),

                        // REGISTER ACCOUNT / LOGOUT
                        InkWell(
                          onTap: authProvider.isLoading
                              ? null
                              : authProvider.isGuest
                              ? _openRegister
                              : _logout,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  authProvider.isGuest
                                      ? Icons.person_add_alt_1
                                      : Icons.logout,
                                  color: authProvider.isGuest
                                      ? AppColor.primary
                                      : Colors.redAccent,
                                  size: 26,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  authProvider.isLoading
                                      ? 'Loading...'
                                      : authProvider.isGuest
                                      ? 'Register Account'
                                      : 'Logout',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: authProvider.isGuest
                                        ? AppColor.primary
                                        : Colors.redAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
