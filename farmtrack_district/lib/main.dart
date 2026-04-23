import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screens/district_login_screen.dart';
import 'screens/district_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getString('officer_email') != null;
  runApp(FarmTrackDistrictApp(isLoggedIn: isLoggedIn));
}

class FarmTrackDistrictApp extends StatelessWidget {
  final bool isLoggedIn;
  const FarmTrackDistrictApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FarmTrack District',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: isLoggedIn ? const DistrictHomeScreen() : const DistrictLoginScreen(),
    );
  }
}
