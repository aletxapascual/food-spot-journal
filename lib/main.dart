import 'package:flutter/material.dart';
import 'screens/activity_log_screen.dart';
import 'screens/add_category_screen.dart';
import 'screens/add_spot_screen.dart';
import 'screens/add_visit_screen.dart';
import 'screens/community_detail_screen.dart';
import 'screens/community_screen.dart';
import 'screens/detail_screen.dart';
import 'screens/home_screen.dart';
import 'screens/lock_screen.dart';

void main() {
  runApp(const FoodSpotJournalApp());
}

/// Root widget of the app.
class FoodSpotJournalApp extends StatelessWidget {
  const FoodSpotJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Food Spot Journal',
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange)),
      initialRoute: '/',
      routes: {
        '/': (context) => const LockScreen(),
        '/home': (context) => const HomeScreen(),
        '/detail': (context) => const DetailScreen(),
        '/add': (context) => const AddSpotScreen(),
        '/visit': (context) => const AddVisitScreen(),
        '/category': (context) => const AddCategoryScreen(),
        '/log': (context) => const ActivityLogScreen(),
        '/community': (context) => const CommunityScreen(),
        '/community-detail': (context) => const CommunityDetailScreen(),
      },
    );
  }
}
