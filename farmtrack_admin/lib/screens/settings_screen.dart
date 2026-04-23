import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _smsAlerts = true;
  bool _fraudAutoBlock = true;
  bool _gpsValidation = true;
  bool _duplicateNidCheck = true;
  String _season = '2024/25';

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const TopBar(title: 'Settings', breadcrumb: 'Administration · Settings'),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Column(children: [
            SectionCard(
              title: 'Season Configuration',
              child: Column(children: [
                _SettingRow(label: 'Active Season', child: DropdownButton<String>(
                  value: _season,
                  underline: const SizedBox(),
                  items: ['2024/25','2023/24','2022/23'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (v) => setState(() => _season = v!),
                )),
                const Divider(color: AppTheme.border, height: 1),
                _SettingRow(label: 'Season Phase', child: const Text('Planting Phase', style: TextStyle(fontSize: 13, color: AppTheme.text2))),
                const Divider(color: AppTheme.border, height: 1),
                _SettingRow(label: 'Registration Deadline', child: const Text('April 30, 2025', style: TextStyle(fontSize: 13, color: AppTheme.text2))),
              ]),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Fraud & Compliance',
              child: Column(children: [
                _SwitchRow(label: 'Auto-block out-of-zone QR scans', value: _fraudAutoBlock, onChanged: (v) => setState(() => _fraudAutoBlock = v)),
                const Divider(color: AppTheme.border, height: 1),
                _SwitchRow(label: 'GPS coordinate validation on registration', value: _gpsValidation, onChanged: (v) => setState(() => _gpsValidation = v)),
                const Divider(color: AppTheme.border, height: 1),
                _SwitchRow(label: 'Duplicate NID detection', value: _duplicateNidCheck, onChanged: (v) => setState(() => _duplicateNidCheck = v)),
              ]),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Notifications',
              child: Column(children: [
                _SwitchRow(label: 'SMS alerts for fraud flags', value: _smsAlerts, onChanged: (v) => setState(() => _smsAlerts = v)),
              ]),
            ),
          ])),
          const SizedBox(width: 14),
          Expanded(child: Column(children: [
            SectionCard(
              title: 'User Management',
              child: Column(children: [
                ...[
                  ('James Mwale',  'National Admin',    'active'),
                  ('Sarah Banda',  'District Officer',  'active'),
                  ('Grace Phiri',  'District Officer',  'active'),
                  ('Peter Chirwa', 'Data Entry',        'inactive'),
                ].map((u) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(children: [
                    CircleAvatar(radius: 14, backgroundColor: AppTheme.green50,
                        child: Text(u.$1.split(' ').map((w) => w[0]).take(2).join(),
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.green600))),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(u.$1, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500)),
                      Text(u.$2, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
                    ])),
                    StatusBadge(status: u.$3),
                  ]),
                )),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.person_add_outlined, size: 14),
                  label: const Text('Add User', style: TextStyle(fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(36),
                    foregroundColor: AppTheme.green600,
                    side: const BorderSide(color: AppTheme.green400),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'System Info',
              child: Column(children: [
                _InfoRow('Version',     'FarmTrack v1.0.0'),
                _InfoRow('Environment', 'Production'),
                _InfoRow('Last Sync',   'Today 10:32 AM'),
                _InfoRow('Database',    'PostgreSQL 15'),
              ]),
            ),
          ])),
        ]),
      )),
    ]);
  }

  Widget _InfoRow(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [
      SizedBox(width: 110, child: Text(k, style: const TextStyle(fontSize: 12, color: AppTheme.text2))),
      Text(v, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
    ]),
  );
}

class _SettingRow extends StatelessWidget {
  final String label;
  final Widget child;
  const _SettingRow({required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
      child,
    ]),
  );
}

class _SwitchRow extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchRow({required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
      Switch(value: value, onChanged: onChanged, activeColor: AppTheme.green600),
    ]),
  );
}
