import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class _StockItem {
  final String warehouse, district, inputType, unit;
  final int available, allocated, total;
  const _StockItem({required this.warehouse, required this.district, required this.inputType,
      required this.unit, required this.available, required this.allocated, required this.total});
  double get pct => available / total;
  String get statusKey => pct > .4 ? (pct > .7 ? 'on_track' : 'delayed') : 'critical';
}

final _mockStock = [
  const _StockItem(warehouse:'Lilongwe Central WH', district:'Lilongwe', inputType:'Urea Fertilizer',  unit:'t',  available:12400, allocated:18000, total:18000),
  const _StockItem(warehouse:'Lilongwe Central WH', district:'Lilongwe', inputType:'Maize Seed',       unit:'kg', available:85000, allocated:120000,total:120000),
  const _StockItem(warehouse:'Blantyre WH',         district:'Blantyre', inputType:'Urea Fertilizer',  unit:'t',  available:8200,  allocated:11000, total:11000),
  const _StockItem(warehouse:'Blantyre WH',         district:'Blantyre', inputType:'CAN Fertilizer',   unit:'t',  available:3100,  allocated:9000,  total:9000),
  const _StockItem(warehouse:'Mzuzu WH',            district:'Mzuzu',    inputType:'Urea Fertilizer',  unit:'t',  available:2100,  allocated:7000,  total:7000),
  const _StockItem(warehouse:'Kasungu WH',          district:'Kasungu',  inputType:'Urea Fertilizer',  unit:'t',  available:800,   allocated:5000,  total:5000),
  const _StockItem(warehouse:'Zomba WH',            district:'Zomba',    inputType:'Herbicide Sachets',unit:'',   available:24000, allocated:32000, total:32000),
  const _StockItem(warehouse:'Salima WH',           district:'Salima',   inputType:'Maize Seed',       unit:'kg', available:18000, allocated:40000, total:40000),
];

class StockScreen extends StatelessWidget {
  const StockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final critical = _mockStock.where((s) => s.statusKey == 'critical').length;
    final totalT   = _mockStock.where((s) => s.unit == 't').fold(0, (a, b) => a + b.available);

    return Column(children: [
      const TopBar(title: 'Stock Levels', breadcrumb: 'Distribution · Stock Levels'),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: [
            Expanded(child: MetricCard(label: 'Warehouses',       value: '8',          sub: 'Across all districts',   accent: AppTheme.green400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Fertilizer Stock', value: '$totalT t',  sub: 'Available nationwide',   accent: AppTheme.teal400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Critical Levels',  value: '$critical',  sub: 'Below 40% threshold',    accent: AppTheme.coral400, subUp: false)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Pending Dispatch', value: '12 loads',   sub: 'Awaiting transport',     accent: AppTheme.amber400, subUp: false)),
          ]),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Warehouse Stock Levels',
            child: Column(children: _mockStock.map((s) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                SizedBox(width: 180, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.inputType, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                  Text(s.warehouse, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
                ])),
                Expanded(child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: s.pct, minHeight: 6,
                    backgroundColor: AppTheme.gray50,
                    valueColor: AlwaysStoppedAnimation(
                      s.statusKey == 'critical' ? AppTheme.coral400 : s.statusKey == 'delayed' ? AppTheme.amber400 : AppTheme.green400,
                    ),
                  ),
                )),
                const SizedBox(width: 10),
                SizedBox(width: 120, child: Text('${s.available.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} / ${s.total.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ${s.unit}',
                    style: const TextStyle(fontSize: 10, color: AppTheme.text2))),
                const SizedBox(width: 8),
                StatusBadge(status: s.statusKey),
              ]),
            )).toList()),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: SectionCard(
              title: 'Low Stock Alerts',
              child: Column(children: _mockStock.where((s) => s.statusKey == 'critical').map((s) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppTheme.coral50, borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.coral400.withValues(alpha: .3))),
                child: Row(children: [
                  const Icon(Icons.warning_amber_rounded, color: AppTheme.coral400, size: 18),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${s.inputType} — ${s.warehouse}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                    Text('Only ${(s.pct * 100).round()}% remaining (${s.available} ${s.unit})',
                        style: const TextStyle(fontSize: 11, color: AppTheme.coral600)),
                  ])),
                  OutlinedButton(
                    onPressed: () {},
                    style: OutlinedButton.styleFrom(foregroundColor: AppTheme.coral600,
                        side: const BorderSide(color: AppTheme.coral400), padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), minimumSize: Size.zero),
                    child: const Text('Request Restock', style: TextStyle(fontSize: 11)),
                  ),
                ]),
              )).toList()),
            )),
          ]),
        ]),
      )),
    ]);
  }
}
