import 'package:cinescope_movie_app/features/constants/colors/app_color.dart';
import 'package:cinescope_movie_app/features/screens/bottom_nav_screen.dart';

import 'package:flutter/material.dart';

class Onboading3Screen extends StatelessWidget {
  const Onboading3Screen({super.key});

  @override
  Widget build(BuildContext context) {
    int widthIndex = 2;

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
                  Container(
                    width: double.infinity,
                    height: 230,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      image: DecorationImage(
                        image: AssetImage(
                          'assets/images/onboading3_images/image1.jpg',
                        ),
                        fit: BoxFit.cover,
                      ),
                    ),
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          height: 230,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Stack(children: []),
                        ),

                        Center(
                          child: CircleAvatar(
                            backgroundColor: AppColor.primary,
                            radius: 35,
                            child: Icon(
                              Icons.play_arrow,
                              size: 32,
                              color: AppColor.darkText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20),
                  Text(
                    textAlign: .center,
                    'Everything About \nEntertainments',
                    style: Theme.of(context).textTheme.headlineLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 30,
                    ),
                  ),

                  SizedBox(height: 10),
                  Text(
                    textAlign: .center,
                    'Watch trailers, explore cast information, and save \nyour favorite content.',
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
                          MaterialPageRoute(builder: (_) => BottomNavScreen()),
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
