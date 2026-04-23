import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/redemption.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all';
  final _history = Redemption.mockHistory();

  List<Redemption> get _filtered => _history.where((r) {
    if (_filter == 'success') return r.success;
    if (_filter == 'failed') return !r.success;
    return true;
  }).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Redemption History')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(children: [
            _Chip(label: 'All',     value: 'all',     current: _filter, onTap: (v) => setState(() => _filter = v)),
            const SizedBox(width: 8),
            _Chip(label: 'Success', value: 'success', current: _filter, onTap: (v) => setState(() => _filter = v)),
            const SizedBox(width: 8),
            _Chip(label: 'Rejected',value: 'failed',  current: _filter, onTap: (v) => setState(() => _filter = v)),
          ]),
        ),
        const SizedBox(height: 12),
        Expanded(child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          itemCount: _filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) => _HistoryCard(redemption: _filtered[i]),
        )),
      ]),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Redemption redemption;
  const _HistoryCard({required this.redemption});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: redemption.success ? AppTheme.green50 : AppTheme.coral50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              redemption.success ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: redemption.success ? AppTheme.green600 : AppTheme.coral400,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(redemption.farmerName,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 2),
            Text('${redemption.inputType} · ${redemption.quantity}',
                style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
            const SizedBox(height: 2),
            Text(redemption.farmerId,
                style: const TextStyle(fontSize: 10, color: AppTheme.text3, fontFamily: 'monospace')),
          ])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: redemption.success ? AppTheme.green50 : AppTheme.coral50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                redemption.success ? 'Redeemed' : 'Rejected',
                style: TextStyle(
                  fontSize: 10, fontWeight: FontWeight.w600,
                  color: redemption.success ? AppTheme.green600 : AppTheme.coral400,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(redemption.timestamp,
                style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
            Text(redemption.couponCode,
                style: const TextStyle(fontSize: 10, color: AppTheme.text3, fontFamily: 'monospace')),
          ]),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label, value, current;
  final ValueChanged<String> onTap;
  const _Chip({required this.label, required this.value, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = value == current;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppTheme.green600 : AppTheme.surface,
          border: Border.all(color: active ? AppTheme.green600 : AppTheme.border),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500,
                color: active ? Colors.white : AppTheme.text2)),
      ),
    );
  }
}
