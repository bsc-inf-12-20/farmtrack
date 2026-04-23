import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/redemption.dart';
import 'dealer_login_screen.dart';

class DealerProfileScreen extends StatelessWidget {
  final DealerProfile dealer;
  const DealerProfileScreen({super.key, required this.dealer});

  Future<void> _logout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text('You will need your dealer credentials to sign back in.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sign out', style: TextStyle(color: AppTheme.coral400)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const DealerLoginScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dealer Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Container(
            width: 72, height: 72,
            decoration: BoxDecoration(color: AppTheme.green600, borderRadius: BorderRadius.circular(18)),
            child: const Icon(Icons.storefront_outlined, color: Colors.white, size: 36),
          ),
          const SizedBox(height: 12),
          Text(dealer.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(dealer.id, style: const TextStyle(fontSize: 12, color: AppTheme.text3, fontFamily: 'monospace')),
          const SizedBox(height: 20),
          Card(child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(children: [
              _InfoRow(Icons.location_on_outlined, 'District',  dealer.district),
              _InfoRow(Icons.store_outlined,        'Location',  dealer.location),
              _InfoRow(Icons.phone_outlined,        'Phone',     dealer.phone),
            ]),
          )),
          const SizedBox(height: 12),
          Card(child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Season Quota', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: _QuotaStat(label: 'Allocated', value: '${dealer.quota}', color: AppTheme.text1)),
                Expanded(child: _QuotaStat(label: 'Used',      value: '${dealer.used}',  color: AppTheme.green600)),
                Expanded(child: _QuotaStat(label: 'Remaining', value: '${dealer.quota - dealer.used}', color: AppTheme.amber400)),
              ]),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: dealer.utilisation, minHeight: 7,
                  backgroundColor: const Color(0xFFF1EFE8),
                  valueColor: AlwaysStoppedAnimation(
                    dealer.utilisation > .9 ? AppTheme.amber400 : AppTheme.green400,
                  ),
                ),
              ),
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

class _QuotaStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _QuotaStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Column(children: [
    Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
    const SizedBox(height: 2),
    Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
  ]);
}
