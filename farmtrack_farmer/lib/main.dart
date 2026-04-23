import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';
import 'services/locale_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getString('farmer_id') != null;
  final localeCode = prefs.getString('locale') ?? 'en';
  runApp(FarmTrackApp(isLoggedIn: isLoggedIn, localeCode: localeCode));
}

class FarmTrackApp extends StatefulWidget {
  final bool isLoggedIn;
  final String localeCode;
  const FarmTrackApp({super.key, required this.isLoggedIn, required this.localeCode});

  @override
  State<FarmTrackApp> createState() => _FarmTrackAppState();
}

class _FarmTrackAppState extends State<FarmTrackApp> {
  late final LocaleProvider _localeProvider;

  @override
  void initState() {
    super.initState();
    _localeProvider = LocaleProvider();
    _localeProvider.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _localeProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FarmTrack Malawi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: _localeProvider.locale,
      supportedLocales: const [Locale('en'), Locale('ny')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: widget.isLoggedIn ? const HomeScreen() : const LoginScreen(),
    );
  }
}
