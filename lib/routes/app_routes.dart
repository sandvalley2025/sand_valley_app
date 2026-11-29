import 'package:flutter/material.dart';
import 'package:sand_valley/screens/splash/splash_screen.dart';
import 'package:sand_valley/screens/home/home_screen.dart';

// Communicate
import 'package:sand_valley/screens/Communicate/Communicate-main.dart';
import 'package:sand_valley/screens/Communicate/Communicate-eng.dart';
import 'package:sand_valley/screens/Communicate/Communicate-call.dart';

// Fertilizer
import 'package:sand_valley/screens/Fertilizer/Fertilizer-main.dart';
import 'package:sand_valley/screens/Fertilizer/Fertilizer-type-one.dart';
import 'package:sand_valley/screens/Fertilizer/Fertilizer-type-two.dart';
import 'package:sand_valley/screens/Fertilizer/Fertilizer.description.dart';

// Insecticide
import 'package:sand_valley/screens/Insecticide/Insecticide-main.dart';
import 'package:sand_valley/screens/Insecticide/Insecticide-type.dart';
import 'package:sand_valley/screens/Insecticide/Insecticide.description.dart';

// Seeds
import 'package:sand_valley/screens/seeds/seed-main.dart';
import 'package:sand_valley/screens/seeds/seed-type.dart';
import 'package:sand_valley/screens/seeds/seed-description.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/': (context) => const SplashScreen(),
    '/home': (context) => const HomeScreen(),

    // Communicate
    '/communicate-main': (context) => const CommunicationPage(),
    '/communicate-eng': (context) => const EngineerPage(),
    '/communicate-call': (context) => const CallPage(),

    // Fertilizer
    '/fertilizer-main': (context) => const FertilizerMainPage(),
    '/fertilizer-type-one': (context) => const FertilizerTypeOnePage(),
    '/fertilizer-type-two': (context) => const FertilizerTypeTwoPage(),
    '/fertilizer-description': (context) => const FertilizerDescriptionPage(),

    // Insecticide
    '/insecticide-main': (context) => const InsecticideMainPage(),
    '/insecticide-type': (context) => InsecticideTypePage(),
    '/insecticide-description': (context) => const InsecticideDescriptionPage(),

    // Seeds
    '/seed-main': (context) => const SeedMainPage(),
    '/seed-type': (context) => const SeedType(),
    '/seed-description': (context) => const SeedDescriptionPage(),
  };
}
