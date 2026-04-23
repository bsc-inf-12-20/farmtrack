import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/district_data.dart';
import 'district_login_screen.dart';

class DistrictProfileScreen extends StatelessWidget {
  final DistrictOfficer officer;
  const DistrictProfileScreen({super.key, required this.officer});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need your credentials to sign back in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: const Text('Sign out', style: TextStyle(color: AppTheme.coral400))),
        ],
      ),
    );
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const DistrictLoginScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Container(
            width: 72, height: 72,
            decoration: const BoxDecoration(color: AppTheme.green600, shape: BoxShape.circle),
            child: Center(
              child: Text(
                officer.name.split(' ').map((w) => w[0]).take(2).join(),
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(officer.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(officer.role, style: const TextStyle(fontSize: 12, color: AppTheme.text3)),
          const SizedBox(height: 20),
          Card(child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              _InfoRow(Icons.map_outlined,      'District', officer.district),
              _InfoRow(Icons.work_outline,      'Role',     officer.role),
              _InfoRow(Icons.business_outlined, 'Ministry', 'Ministry of Agriculture'),
            ]),
          )),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, size: 16),
            label: const Text('Sign Out'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.coral400,
              side: const BorderSide(color: AppTheme.coral400),
              minimumSize: const Size.fromHeight(44),
            ),
          ),
        ]),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    child: Row(children: [
      Icon(icon, size: 15, color: AppTheme.text3),
      const SizedBox(width: 10),
      Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
      const Spacer(),
      Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}
