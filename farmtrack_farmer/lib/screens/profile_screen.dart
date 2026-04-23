import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/farmer.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../services/locale_provider.dart';
import '../widgets/offline_banner.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final Farmer farmer;
  const ProfileScreen({super.key, required this.farmer});

  Future<void> _logout(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l.signOutConfirmTitle),
        content: Text(l.signOutConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text(l.signOut, style: const TextStyle(color: AppTheme.coral400))),
        ],
      ),
    );
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.myProfileTitle)),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Container(
                  width: 72, height: 72,
                  decoration: const BoxDecoration(color: AppTheme.green600, shape: BoxShape.circle),
                  child: Center(
                    child: Text(
                      farmer.name.split(' ').map((w) => w[0]).take(2).join(),
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(farmer.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(farmer.id, style: const TextStyle(fontSize: 12, color: AppTheme.text3, fontFamily: 'monospace')),
                const SizedBox(height: 20),
                _InfoCard(items: [
                  _InfoItem(icon: Icons.location_on_outlined, label: l.district, value: farmer.district),
                  _InfoItem(icon: Icons.home_outlined, label: l.village, value: farmer.village),
                  _InfoItem(icon: Icons.phone_outlined, label: l.phone, value: farmer.phone),
                  _InfoItem(icon: Icons.grass_outlined, label: l.farmSize, value: l.hectares(farmer.farmSizeHa.toString())),
                ]),
                const SizedBox(height: 12),
                _InfoCard(items: [
                  _InfoItem(
                    icon: Icons.verified_outlined,
                    label: l.registrationStatus,
                    value: farmer.status[0].toUpperCase() + farmer.status.substring(1),
                    valueColor: farmer.status == 'verified' ? AppTheme.green600 : AppTheme.amber400,
                  ),
                ]),
                const SizedBox(height: 12),
                // Language switcher
                _LanguageSwitcher(l: l),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: () => _logout(context),
                  icon: const Icon(Icons.logout, size: 16),
                  label: Text(l.signOut),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.coral400,
                    side: const BorderSide(color: AppTheme.coral400),
                    minimumSize: const Size.fromHeight(44),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageSwitcher extends StatelessWidget {
  final AppLocalizations l;
  const _LanguageSwitcher({required this.l});

  @override
  Widget build(BuildContext context) {
    final provider = LocaleProvider();
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Row(children: [
          const Icon(Icons.language_outlined, size: 16, color: AppTheme.text3),
          const SizedBox(width: 10),
          Text(l.language, style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
          const Spacer(),
          _LangChip(
            label: l.english, code: 'en',
            onTap: () => provider.setLocale(const Locale('en')),
          ),
          const SizedBox(width: 6),
          _LangChip(
            label: l.chichewa, code: 'ny',
            onTap: () => provider.setLocale(const Locale('ny')),
          ),
        ]),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label, code;
  final VoidCallback onTap;
  const _LangChip({required this.label, required this.code, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final current = Localizations.localeOf(context).languageCode;
    final active = current == code;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppTheme.green600 : AppTheme.bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppTheme.text2)),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<_InfoItem> items;
  const _InfoCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(children: items.map((item) => _InfoRow(item: item)).toList()),
      ),
    );
  }
}

class _InfoItem {
  final IconData icon;
  final String label, value;
  final Color? valueColor;
  const _InfoItem({required this.icon, required this.label, required this.value, this.valueColor});
}

class _InfoRow extends StatelessWidget {
  final _InfoItem item;
  const _InfoRow({required this.item});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      child: Row(children: [
        Icon(item.icon, size: 16, color: AppTheme.text3),
        const SizedBox(width: 10),
        Text(item.label, style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
        const Spacer(),
        Text(item.value,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                color: item.valueColor ?? const Color(0xFF1A1A18))),
      ]),
    );
  }
}
