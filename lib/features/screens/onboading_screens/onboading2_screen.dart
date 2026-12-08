import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/screens/bottom_nav_screen.dart';
import 'package:cinescope_movie_app/features/screens/onboading_screens/onboading3_screen.dart';

import 'package:flutter/material.dart';

class Onboading2Screen extends StatelessWidget {
  const Onboading2Screen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> onboadingImages = [
      ('assets/images/onboading2_images/image1.jpg'),
      ('assets/images/onboading2_images/image2.jpg'),
      ('assets/images/onboading2_images/image3.jpg'),
    ];

    int borderIndex = 1;
    int widthIndex = 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,

        automaticallyImplyLeading: false,

        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Icon(Icons.movie_filter, color: AppColor.primary, size: 30),

              SizedBox(width: 15),

              Text(
                'CineScrope',
                style: Theme.of(context).textTheme.displayLarge!.copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ),

        actionsPadding: EdgeInsets.symmetric(horizontal: 16),
        actions: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BottomNavScreen()),
            ),
            child: Text(
              'Skip',
              style: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: Colors.grey.withValues(alpha: 0.5),
                fontSize: 20,
              ),
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: .center,
                crossAxisAlignment: .center,
                children: [
                  Row(
                    children: [
                      ...List.generate(
                        onboadingImages.length,
                        (index) => Expanded(
                          child: Container(
                            height: index == borderIndex ? 220 : 200,
                            margin: EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),

                              border: Border.all(
                                color: index == borderIndex
                                    ? AppColor.primary
                                    : Colors.transparent,

                                width: 3,
                              ),

                              image: DecorationImage(
                                image: AssetImage(onboadingImages[index]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),
                  Text(
                    'Explore Your Favorite Shows',
                    style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 30,
                    ),
                  ),

                  SizedBox(height: 10),
                  Text(
                    textAlign: .center,
                    'Find exciting TV series, discover new genres, and \nexplore every reason.',
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: 0.6),
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),

            Align(
              alignment: .bottomCenter,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: .center,
                    children: [
                      ...List.generate(
                        3,
                        (index) => Container(
                          width: index == widthIndex ? 20 : 10,
                          height: 10,
                          margin: EdgeInsets.symmetric(horizontal: 5),
                          decoration: BoxDecoration(
                            color: index == widthIndex
                                ? AppColor.primary
                                : Colors.grey.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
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
                          Theme.of(context).colorScheme.onPrimary,
                        ),

                        textStyle: WidgetStatePropertyAll(
                          Theme.of(context).textTheme.titleSmall!
                              .copyWith(fontWeight: .w900, fontSize: 16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => Onboading3Screen()),
                        );
                      },

                      label: Text('Next'),

                      icon: Icon(Icons.arrow_forward),

                      iconAlignment: .end,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
