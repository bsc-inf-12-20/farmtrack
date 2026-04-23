import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/district_data.dart';

class DistrictAlertsScreen extends StatefulWidget {
  final List<DistrictAlert> alerts;
  const DistrictAlertsScreen({super.key, required this.alerts});
  @override
  State<DistrictAlertsScreen> createState() => _DistrictAlertsScreenState();
}

class _DistrictAlertsScreenState extends State<DistrictAlertsScreen> {
  final _resolved = <int>{};

  @override
  Widget build(BuildContext context) {
    final active = widget.alerts.asMap().entries.where((e) => !_resolved.contains(e.key)).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('District Alerts'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: AppTheme.coral50, borderRadius: BorderRadius.circular(20)),
            child: Text('${active.length} active',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.coral600)),
          ),
        ],
      ),
      body: active.isEmpty
          ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.check_circle_outline, color: AppTheme.green400, size: 48),
              SizedBox(height: 12),
              Text('All alerts resolved', style: TextStyle(fontSize: 15, color: AppTheme.text2)),
            ]))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: active.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _AlertCard(
                alert: active[i].value,
                onResolve: () => setState(() => _resolved.add(active[i].key)),
              ),
            ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final DistrictAlert alert;
  final VoidCallback onResolve;
  const _AlertCard({required this.alert, required this.onResolve});

  @override
  Widget build(BuildContext context) {
    final isHigh = alert.priority == 'high';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHigh ? AppTheme.coral50 : AppTheme.amber50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isHigh ? AppTheme.coral400.withOpacity(.3) : AppTheme.amber400.withOpacity(.3)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(
            isHigh ? Icons.warning_rounded : Icons.info_outline,
            color: isHigh ? AppTheme.coral400 : AppTheme.amber400,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(alert.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isHigh ? AppTheme.coral50 : AppTheme.amber50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: isHigh ? AppTheme.coral400 : AppTheme.amber400),
            ),
            child: Text(
              isHigh ? 'High' : alert.priority == 'medium' ? 'Medium' : 'Low',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                  color: isHigh ? AppTheme.coral600 : AppTheme.amber600),
            ),
          ),
        ]),
        const SizedBox(height: 6),
        Text(alert.description, style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
        const SizedBox(height: 4),
        Row(children: [
          const Icon(Icons.location_on_outlined, size: 12, color: AppTheme.text3),
          const SizedBox(width: 4),
          Text(alert.village, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: OutlinedButton(
            onPressed: onResolve,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.green600,
              side: const BorderSide(color: AppTheme.green400),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: const Text('Mark Resolved', style: TextStyle(fontSize: 12)),
          )),
          const SizedBox(width: 10),
          Expanded(child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.text2,
              side: const BorderSide(color: AppTheme.border),
              padding: const EdgeInsets.symmetric(vertical: 8),
            ),
            child: const Text('Escalate', style: TextStyle(fontSize: 12)),
          )),
        ]),
      ]),
    );
  }
}
