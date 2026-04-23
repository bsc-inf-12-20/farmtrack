import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/data.dart';
import '../widgets/shared.dart';

class FraudScreen extends StatefulWidget {
  const FraudScreen({super.key});
  @override
  State<FraudScreen> createState() => _FraudScreenState();
}

class _FraudScreenState extends State<FraudScreen> {
  final _alerts = FraudAlert.mock();
  final _dismissed = <int>{};

  @override
  Widget build(BuildContext context) {
    final active = _alerts.asMap().entries.where((e) => !_dismissed.contains(e.key)).toList();
    return Column(children: [
      TopBar(
        title: 'Fraud Alerts',
        breadcrumb: 'Compliance · Fraud Alerts',
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppTheme.coral50, borderRadius: BorderRadius.circular(20)),
            child: Text('${active.length} unresolved',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.coral600)),
          ),
        ],
      ),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Summary stats
          Row(children: [
            Expanded(child: MetricCard(label: 'Total Flags', value: '38', sub: 'All time', accent: AppTheme.coral400, subUp: false)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Resolved', value: '35', sub: '92% resolution rate', accent: AppTheme.green400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Unresolved', value: '${active.length}', sub: 'Needs attention', accent: AppTheme.amber400, subUp: false)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Auto-blocked', value: '12', sub: 'QR out-of-zone', accent: AppTheme.blue400)),
          ]),
          const SizedBox(height: 20),
          SectionCard(
            title: 'Active Alerts',
            child: Column(
              children: active.isEmpty
                  ? [const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('No active alerts', style: TextStyle(color: AppTheme.text3))),
                    )]
                  : active.map((entry) => _AlertRow(
                      alert: entry.value,
                      onResolve: () => setState(() => _dismissed.add(entry.key)),
                    )).toList(),
            ),
          ),
        ]),
      )),
    ]);
  }
}

class _AlertRow extends StatelessWidget {
  final FraudAlert alert;
  final VoidCallback onResolve;
  const _AlertRow({required this.alert, required this.onResolve});

  @override
  Widget build(BuildContext context) {
    final isHigh = alert.priority == 'high';
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHigh ? AppTheme.coral50 : AppTheme.amber50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: isHigh ? AppTheme.coral400.withValues(alpha: .3) : AppTheme.amber400.withValues(alpha: .3)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Center(child: Text(alert.icon, style: const TextStyle(fontSize: 16))),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(alert.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            StatusBadge(status: alert.priority),
          ]),
          const SizedBox(height: 3),
          Text('${alert.description} · ${alert.district}',
              style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
          const SizedBox(height: 3),
          Text(alert.meta, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
        ])),
        const SizedBox(width: 12),
        Column(children: [
          OutlinedButton(
            onPressed: onResolve,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.green600,
              side: const BorderSide(color: AppTheme.green400),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
            ),
            child: const Text('Resolve', style: TextStyle(fontSize: 12)),
          ),
          const SizedBox(height: 6),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.text2,
              side: const BorderSide(color: AppTheme.border),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              minimumSize: Size.zero,
            ),
            child: const Text('Investigate', style: TextStyle(fontSize: 12)),
          ),
        ]),
      ]),
    );
  }
}
