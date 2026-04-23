import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screens/dealer_login_screen.dart';
import 'screens/dealer_home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getString('dealer_id') != null;
  runApp(FarmTrackDealerApp(isLoggedIn: isLoggedIn));
}

class FarmTrackDealerApp extends StatelessWidget {
  final bool isLoggedIn;
  const FarmTrackDealerApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FarmTrack Dealer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: isLoggedIn ? const DealerHomeScreen() : const DealerLoginScreen(),
    );
  }
}
