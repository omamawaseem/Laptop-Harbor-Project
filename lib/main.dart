import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pract25/Onboarding.dart';
import 'package:pract25/admin_pages/dashboard.dart';
import 'package:pract25/data/HomePage.dart';
import 'package:pract25/navigation_menu.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final bool seenOnboarding = prefs.getBool('seenOnboarding') ?? false;

  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyA32fg1X_5HeyuIjfdtqLpWANFdRa3nIY8",
      projectId: "laptopharbor-3e364",
      storageBucket: "laptopharbor.appspot.com",
      messagingSenderId: "277476300813",
      appId: "1:277476300813:android:6c1bbd1c49f888fae91d44",
    ),
  );

  runApp(MyApp(seenOnboarding: seenOnboarding,));
}

class MyApp extends StatelessWidget {
  final bool seenOnboarding;
  const MyApp({super.key, required this.seenOnboarding});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(

      theme: ThemeData(
        textTheme: GoogleFonts.montserratTextTheme(
          Theme.of(context).textTheme
        )
      ),
      debugShowCheckedModeBanner: false,
// home: DashboardPage(),
        home:seenOnboarding ? const NavigationMenu() : const Onboarding(),
      // home: Homepage(),
    );
  }
}
