import 'package:flutter/material.dart';
import 'package:pract25/data/SignUp.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:animate_do/animate_do.dart';
import 'navigation_menu.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  final controller = PageController();
  bool isLastPage = false;

  final Color brown = const Color(0xFF603813);
  final Color darkGray = const Color(0xFF4F4C4D);
  final Color coolGray = const Color(0xFF8E98A8);
  final Color black = const Color(0xFF000000);

  Widget buildPage({
    required String urlImage,
    required String title,
    required String subtitle,
  }) =>
      Container(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FadeInDown(
              duration: const Duration(milliseconds: 1200),
              child: Image.asset(urlImage, height: 250, fit: BoxFit.contain),
            ),
            const SizedBox(height: 30),
            Text(
              title,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            Text(
              subtitle,
              style: TextStyle(fontSize: 18, color: darkGray),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: coolGray.withOpacity(0.05),
        body: Column(
          children: [
            // PageView (full height)
            Expanded(
              child: PageView(
                onPageChanged: (value) {
                  setState(() {
                    isLastPage = value == 3;
                  });
                },
                controller: controller,
                children: [
                  buildPage(
                    urlImage: "Images/undraw_selecting.png",
                    title: "Explore Laptops",
                    subtitle:
                    "Browse top brands and latest models—all in one place.",
                  ),
                  buildPage(
                    urlImage: "Images/add-to-cart.png",
                    title: "Smart Shopping Cart",
                    subtitle:
                    "Add items to your cart and shop with confidence.",
                  ),
                  buildPage(
                    urlImage: "Images/location-tracking.png",
                    title: "Track Your Orders",
                    subtitle:
                    "Stay updated with real-time order tracking and notifications.",
                  ),
                  buildPage(
                    urlImage: "Images/wishlist.png",
                    title: "Wishlist & Deals",
                    subtitle:
                    "Add laptops to your wishlist and grab exclusive offers.",
                  ),
                ],
              ),
            ),

            // Bottom Controls (Skip / Indicator / Next OR Get Started)
            isLastPage
                ? Container(
              margin: const EdgeInsets.all(20),
              child: SizedBox(
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: brown,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    minimumSize: const Size.fromHeight(60),
                  ),
                  onPressed: () async {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('seenOnboarding', true);

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const Signup()),
                    );
                  },
                  child: const Text("Get Started"),
                ),
              ),
            )

                : Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () {
                      controller.jumpToPage(3);
                    },
                    child: Text(
                      "Skip",
                      style: TextStyle(fontSize: 18, color: brown),
                    ),
                  ),
                  SmoothPageIndicator(
                    controller: controller,
                    count: 4,
                    effect: ExpandingDotsEffect(
                      expansionFactor: 4,
                      spacing: 12,
                      radius: 12,
                      dotHeight: 12,
                      dotWidth: 12,
                      dotColor: coolGray,
                      activeDotColor: brown,
                      paintStyle: PaintingStyle.fill,
                    ),
                    onDotClicked: (index) {
                      controller.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    },
                  ),
                  TextButton(
                    onPressed: () {
                      controller.nextPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Text(
                      "Next",
                      style: TextStyle(fontSize: 18, color: brown),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
