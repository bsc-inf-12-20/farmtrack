import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'widgets/sidebar.dart';
import 'screens/dashboard_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/registry_screen.dart';
import 'screens/register_screen.dart';
import 'screens/coupons_screen.dart';
import 'screens/distribution_screen.dart';
import 'screens/dealers_screen.dart';
import 'screens/stock_screen.dart';
import 'screens/fraud_screen.dart';
import 'screens/audit_screen.dart';
import 'screens/reports_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/districts_screen.dart';

void main() {
  runApp(const FarmTrackAdminApp());
}

class FarmTrackAdminApp extends StatelessWidget {
  const FarmTrackAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FarmTrack Admin',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AdminShell(),
    );
  }
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  String _page = 'dashboard';

  Widget _buildPage() => switch (_page) {
    'dashboard'    => DashboardScreen(onNav: _nav),
    'analytics'    => const AnalyticsScreen(),
    'registry'     => const RegistryScreen(),
    'register'     => const RegisterScreen(),
    'coupons'      => const CouponsAdminScreen(),
    'distribution' => const DistributionScreen(),
    'dealers'      => const DealersAdminScreen(),
    'stock'        => const StockScreen(),
    'fraud'        => const FraudScreen(),
    'audit'        => const AuditScreen(),
    'reports'      => const ReportsScreen(),
    'settings'     => const SettingsScreen(),
    'districts'    => const DistrictsScreen(),
    _              => DashboardScreen(onNav: _nav),
  };

  void _nav(String page) => setState(() => _page = page);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(children: [
        Sidebar(current: _page, onNav: _nav),
        const VerticalDivider(width: 1, color: AppTheme.border),
        Expanded(child: _buildPage()),
      ]),
    );
  }
}
