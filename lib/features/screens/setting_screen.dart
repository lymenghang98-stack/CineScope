import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:cinescope_movie_app/features/providers/theme_provider.dart';
import 'package:cinescope_movie_app/features/screens/auth/login_screen.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  bool pushNotifications = true;
  bool autoPlayTrailers = false;

  String selectedLanguage = 'English (US)';

  static const cardColor = Color(0xFF16161D);
  static const purple = Color(0xFF8B5CF6);

  // Change app theme globally
  void _changeTheme(ThemeMode mode) {
    context.read<ThemeProvider>().changeTheme(mode);
  }

  // Change language
  void _selectLanguage() {
    final languages = ['English (US)', 'Khmer', 'Japanese'];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          backgroundColor: cardColor,
          title: Text('Select Language', style: TextStyle(color: Colors.white)),
          children: [
            RadioGroup<String>(
              groupValue: selectedLanguage,
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedLanguage = value;
                });

                Navigator.pop(dialogContext);
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: languages.map((language) {
                  return RadioListTile<String>(
                    value: language,
                    activeColor: purple,
                    title: Text(
                      language,
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  // Push notification setting
  void _toggleNotifications(bool value) {
    setState(() {
      pushNotifications = value;
    });
  }

  // Auto-play trailers setting
  void _toggleAutoPlay(bool value) {
    setState(() {
      autoPlayTrailers = value;
    });
  }

  // Clear search history
  void _clearSearchHistory() {
    _showConfirmation(
      title: 'Clear Search History',
      message: 'Are you sure you want to clear your search history?',
      onConfirm: () {
        // Connect your search history database here.
        _showMessage('Connect your search history database here.');
      },
    );
  }

  // Clear image cache
  void _clearCache() {
    _showConfirmation(
      title: 'Clear Cache',
      message: 'Are you sure you want to clear the image cache?',
      onConfirm: () {
        imageCache.clear();
        imageCache.clearLiveImages();

        _showMessage('Image cache cleared successfully.');
      },
    );
  }

  // Edit profile
  void _editProfile() {
    _showMessage('Connect your Edit Profile screen here.');
  }

  // Change password
  void _changePassword() {
    _showMessage('Connect your Change Password screen here.');
  }

  // Logout
  void _logout() {
    _showConfirmation(
      title: 'Logout',
      message: 'Are you sure you want to logout?',
      onConfirm: () {
        // Connect your Firebase sign-out method here first.
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      },
    );
  }

  // About CineScope
  void _aboutCineScope() {
    _showInformation(
      'About CineScope',
      'CineScope helps you discover movies and TV shows, '
          'explore details, and organize your favorites.',
    );
  }

  // Handle setting row taps
  void _handleSettingTap(String title) {
    switch (title) {
      case 'Language':
        _selectLanguage();
        break;

      case 'Clear Search History':
        _clearSearchHistory();
        break;

      case 'Clear Cache':
        _clearCache();
        break;

      case 'Edit Profile':
        _editProfile();
        break;

      case 'Change Password':
        _changePassword();
        break;

      case 'Logout':
        _logout();
        break;

      case 'About CineScope':
        _aboutCineScope();
        break;
    }
  }

  // Confirmation dialog
  void _showConfirmation({
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: Text(message, style: const TextStyle(color: Colors.grey)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                onConfirm();
              },
              child: const Text('Confirm', style: TextStyle(color: purple)),
            ),
          ],
        );
      },
    );
  }

  // Information dialog
  void _showInformation(String title, String message) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: Text(message, style: const TextStyle(color: Colors.grey)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Close', style: TextStyle(color: purple)),
            ),
          ],
        );
      },
    );
  }

  // Snackbar message
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();

    final themes = [ThemeMode.light, ThemeMode.dark, ThemeMode.system];

    final themeLabels = ['Light', 'Dark', 'System'];

    final currentThemeIndex = themes.indexOf(themeProvider.themeMode);

    final sections = [
      {
        'label': 'PREFERENCES',
        'rows': [
          {
            'title': 'Language',
            'trailing': Text(
              selectedLanguage,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          },
          {
            'title': 'Push Notifications',
            'trailing': SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: pushNotifications,
                activeColor: purple,
                onChanged: (value) {
                  if (value != null) {
                    _toggleNotifications(value);
                  }
                },
              ),
            ),
          },
          {
            'title': 'Auto-play Trailers',
            'trailing': SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: autoPlayTrailers,
                activeColor: purple,
                onChanged: (value) {
                  if (value != null) {
                    _toggleAutoPlay(value);
                  }
                },
              ),
            ),
          },
          {
            'title': 'Clear Search History',
            'trailing': const Icon(
              Icons.delete_outline,
              size: 26,
              color: Colors.grey,
            ),
          },
          {
            'title': 'Clear Cache',
            'trailing': Text(
              '12 MB',
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          },
        ],
      },
      {
        'label': 'ACCOUNT',
        'rows': [
          {
            'title': 'Edit Profile',
            'trailing': const Icon(
              Icons.chevron_right,
              size: 26,
              color: Colors.grey,
            ),
          },
          {
            'title': 'Change Password',
            'trailing': const Icon(
              Icons.chevron_right,
              size: 26,
              color: Colors.grey,
            ),
          },
          {'title': 'Logout', 'trailing': const SizedBox(), 'red': true},
        ],
      },
      {
        'label': 'ABOUT',
        'rows': [
          {
            'title': 'App Version',
            'trailing': Text(
              '1.1.0',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          },
          {
            'title': 'About CineScope',
            'trailing': const Icon(
              Icons.chevron_right,
              size: 26,
              color: Colors.grey,
            ),
          },
        ],
      },
    ];

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ---------- HEADER ----------
              Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        size: 18,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.surface,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ---------- APPEARANCE ----------
              Text(
                'APPEARANCE',
                style: Theme.of(context).textTheme.titleLarge!
                    .copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),

              const SizedBox(height: 6),

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theme Mode',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.surface,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColor.lightBorder,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: List.generate(themes.length, (i) {
                          final isSelected = currentThemeIndex == i;

                          return Expanded(
                            child: GestureDetector(
                              onTap: () {
                                _changeTheme(themes[i]);
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColor.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Center(
                                  child: Text(
                                    themeLabels[i],
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: isSelected
                                          ? Colors.white
                                          : AppColor.bgColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ---------- OTHER SECTIONS ----------
              ...sections.map((section) {
                final rows = section['rows'] as List<Map<String, dynamic>>;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section['label'] as String,
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.outline
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        child: Column(
                          children: List.generate(rows.length, (i) {
                            final row = rows[i];
                            final isRed = row['red'] == true;
                            final title = row['title'] as String;

                            return Column(
                              children: [
                                InkWell(
                                  onTap:
                                      title == 'Push Notifications' ||
                                          title == 'Auto-play Trailers' ||
                                          title == 'App Version'
                                      ? null
                                      : () => _handleSettingTap(title),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          title,
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: isRed
                                                ? Colors.redAccent
                                                : Theme.of(context)
                                                      .colorScheme
                                                      .surface,
                                          ),
                                        ),
                                        row['trailing'] as Widget,
                                      ],
                                    ),
                                  ),
                                ),

                                if (i != rows.length - 1)
                                  Divider(
                                    height: 1,
                                    color: AppColor.darkBorder,
                                  ),
                              ],
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
