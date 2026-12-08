import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:flutter/material.dart';

class VerifyOtpScreen extends StatelessWidget {
  final String email;

  const VerifyOtpScreen({super.key, required this.email});

  static const bgColor = Color(0xFF0D0D12);
  static const cardColor = Color(0xFF16161D);
  static const purple = Color(0xFF8B5CF6);

  TextStyle _titleStyle(BuildContext context) {
    return Theme.of(context).textTheme.displayLarge!
        .copyWith(color: Theme.of(context).colorScheme.onSurface);
  }

  TextStyle _subtitleStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleLarge!.copyWith(color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: cardColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white24),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    const Center(
                      child: Icon(
                        Icons.mark_email_read_outlined,
                        size: 65,
                        color: purple,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Center(
                      child: Text(
                        'Check Your Email',
                        style: _titleStyle(context),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Center(
                      child: Text(
                        'We sent a password-reset link to:',
                        textAlign: TextAlign.center,
                        style: _subtitleStyle(context),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Center(
                      child: Text(
                        email,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium!
                            .copyWith(
                              color: purple,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Center(
                      child: Text(
                        'Open the email and follow the password-reset link. '
                        'You can then create a new password securely.',
                        textAlign: TextAlign.center,
                        style: _subtitleStyle(context),
                      ),
                    ),

                    const SizedBox(height: 28),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.popUntil(context, (route) => route.isFirst);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: purple,
                          foregroundColor: AppColor.lightText,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          'Back to Login',
                          style: Theme.of(context).textTheme.titleMedium!
                              .copyWith(color: AppColor.lightText),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
