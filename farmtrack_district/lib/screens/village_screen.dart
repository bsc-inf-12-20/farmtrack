import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/district_data.dart';

class VillageScreen extends StatelessWidget {
  final List<VillageProgress> villages;
  const VillageScreen({super.key, required this.villages});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Village Progress')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: villages.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _VillageCard(village: villages[i]),
      ),
    );
  }
}

class _VillageCard extends StatelessWidget {
  final VillageProgress village;
  const _VillageCard({required this.village});

  @override
  Widget build(BuildContext context) {
    final regColor = village.regPct >= .8 ? AppTheme.green400
        : village.regPct >= .6 ? AppTheme.amber400 : AppTheme.coral400;
    final distColor = village.distributed >= .8 ? AppTheme.green400
        : village.distributed >= .6 ? AppTheme.amber400 : AppTheme.coral400;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.location_on_outlined, color: AppTheme.green600, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(village.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              Text(village.ta, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
            ])),
            _StatusPill(pct: village.regPct),
          ]),
          const SizedBox(height: 14),
          _ProgressRow(
            label: 'Registrations',
            value: '${village.registered} / ${village.target}',
            pct: village.regPct,
            color: regColor,
          ),
          const SizedBox(height: 8),
          _ProgressRow(
            label: 'Distribution',
            value: '${(village.distributed * 100).round()}%',
            pct: village.distributed,
            color: distColor,
          ),
        ]),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  final String label, value;
  final double pct;
  final Color color;
  const _ProgressRow({required this.label, required this.value, required this.pct, required this.color});

  @override
  Widget build(BuildContext context) => Row(children: [
    SizedBox(width: 100, child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.text2))),
    Expanded(child: ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value: pct, minHeight: 5,
        backgroundColor: AppTheme.gray50,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    )),
    const SizedBox(width: 8),
    Text(value, style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
  ]);
}

class _StatusPill extends StatelessWidget {
  final double pct;
  const _StatusPill({required this.pct});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = pct >= .8
        ? (AppTheme.green50, AppTheme.green600, 'On Track')
        : pct >= .6
            ? (AppTheme.amber50, AppTheme.amber600, 'Delayed')
            : (AppTheme.coral50, AppTheme.coral600, 'Critical');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}
