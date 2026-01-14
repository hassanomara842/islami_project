import 'package:eslamy/app_colors.dart';
import 'package:eslamy/azkar_details_screen.dart';
import 'package:eslamy/hadeth_details_screen.dart';
import 'package:eslamy/home_screen.dart';
import 'package:eslamy/intro_screen.dart';
import 'package:eslamy/splash_screen.dart';
import 'package:eslamy/sura_details_screen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Eslamy',
      theme: ThemeData(
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: Colors.transparent,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: TextStyle(
              color: AppColors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: AppColors.primary,
            selectedItemColor: AppColors.white,
            unselectedItemColor: AppColors.black,
            showSelectedLabels: true,
            showUnselectedLabels: false,
            type: BottomNavigationBarType.fixed,
          )),
      initialRoute: SplashScreen.routeName,
      routes: {
        SplashScreen.routeName: (context) => const SplashScreen(),
        IntroScreen.routeName: (context) => const IntroScreen(),
        HomeScreen.routeName: (context) => const HomeScreen(),
        SouraDetailsScreen.routeName: (context) => const SouraDetailsScreen(),
        HadethDetailsScreen.routeName: (context) => const HadethDetailsScreen(),
        AzkarDetailsScreen.routeName: (context) => const AzkarDetailsScreen(),
      },
    );
  }
}
