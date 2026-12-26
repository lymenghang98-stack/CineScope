import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/screens/bottom_nav_screen.dart';
import 'package:cinescope_movie_app/features/screens/onboading_screens/onboading1_screen.dart';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        actionsPadding: EdgeInsets.symmetric(horizontal: 16),
        actions: [
          Text(
            'v2.4.0',
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              color: const Color.fromARGB(113, 255, 255, 255),
              fontSize: 14,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              width: .infinity,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.7,
                  center: .center,
                  colors: [
                    const Color.fromARGB(
                      3,
                      104,
                      62,
                      175,
                    ).withValues(alpha: 0.6),
                    Colors.black,
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .center,
                children: [
                  Card(
                    color: AppColor.darkText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadiusGeometry.circular(22),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Card(
                        color: AppColor.primary,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),

                          child: Icon(
                            Icons.movie_filter,
                            color: AppColor.darkText,
                            size: 42,
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 20),
                  Text(
                    'CineScrope',
                    style: Theme.of(context).textTheme.displayLarge!
                        .copyWith(color: AppColor.lightText, fontSize: 28),
                  ),

                  SizedBox(height: 10),
                  Text(
                    'Discover, Explore, Experience',
                    style: Theme.of(context).textTheme.bodyLarge!
                        .copyWith(color: AppColor.primary80),
                  ),

                  Lottie.asset(
                    'assets/lotties/loading.json',
                    width: 150,
                    delegates: LottieDelegates(
                      values: [
                        ValueDelegate.color(const [
                          '**',
                        ], value: AppColor.secondary),
                      ],
                    ),
                  ),

                  Text(
                    'Loading TMBD catalog...',
                    style: Theme.of(context).textTheme.bodySmall!
                        .copyWith(color: AppColor.primary80),
                  ),
                ],
              ),
            ),
          ),

          Align(
            alignment: .bottomCenter,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ButtonStyle(
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        backgroundColor: WidgetStatePropertyAll(
                          AppColor.primary,
                        ),

                        foregroundColor: WidgetStatePropertyAll(
                          AppColor.darkText,
                        ),

                        textStyle: WidgetStatePropertyAll(
                          Theme.of(context).textTheme.titleSmall!
                              .copyWith(fontWeight: .w900, fontSize: 16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => Onboading1Screen()),
                        );
                      },
                      child: Text('Continue as First-Time User'),
                    ),
                  ),
                ),

                SizedBox(height: 10),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      style: ButtonStyle(
                        backgroundColor: WidgetStatePropertyAll(
                          Colors.transparent,
                        ),

                        side: WidgetStatePropertyAll(
                          BorderSide(
                            color: AppColor.lightText.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        shape: WidgetStatePropertyAll(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),

                        foregroundColor: WidgetStatePropertyAll(
                          AppColor.lightText,
                        ),

                        textStyle: WidgetStatePropertyAll(
                          Theme.of(context).textTheme.titleSmall!
                              .copyWith(fontWeight: .w900, fontSize: 16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => BottomNavScreen()),
                        );
                      },
                      child: Text('Jump to Home'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 35),
        ],
      ),
    );
  }
}
