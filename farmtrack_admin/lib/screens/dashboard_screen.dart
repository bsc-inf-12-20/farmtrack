import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/data.dart';
import '../widgets/shared.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<String> onNav;
  const DashboardScreen({super.key, required this.onNav});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      TopBar(
        title: 'National Overview Dashboard',
        breadcrumb: 'FarmTrack Malawi · March 2025',
        actions: [
          _AlertChip(onTap: () => onNav('fraud')),
          const SizedBox(width: 8),
          _TbBtn(label: '↓ Export', onTap: () {}),
          const SizedBox(width: 8),
          _TbBtn(label: '+ Register Farmer', primary: true, onTap: () => onNav('register')),
        ],
      ),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Metrics row
          Row(children: const [
            Expanded(child: MetricCard(label: 'Registered Farmers',   value: '847,302', sub: '↑ 12,450 this month', accent: AppTheme.green400)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Coupons Redeemed',     value: '614,881', sub: '72.6% redemption rate', accent: AppTheme.teal400)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Fertilizer Distributed',value: '123,440 t', sub: '68% of national target', accent: AppTheme.amber400, subUp: false)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Fraud Flags (Total)',  value: '38', sub: '3 unresolved today', accent: AppTheme.coral400, subUp: false)),
          ]),
          const SizedBox(height: 14),
          // Main content row
          IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(flex: 5, child: _DistrictCard()),
            const SizedBox(width: 14),
            Expanded(flex: 4, child: Column(children: [
              _MapCard(),
              const SizedBox(height: 14),
              _InputTargetsCard(),
            ])),
          ])),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _RecentRegistrationsCard(onNav: onNav)),
            const SizedBox(width: 14),
            Expanded(child: _FraudSummaryCard(onNav: onNav)),
          ]),
        ]),
      )),
    ]);
  }
}

class _AlertChip extends StatelessWidget {
  final VoidCallback onTap;
  const _AlertChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: AppTheme.coral50, borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppTheme.coral400, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          const Text('3 active fraud alerts', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppTheme.coral600)),
        ]),
      ),
    );
  }
}

class _TbBtn extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback onTap;
  const _TbBtn({required this.label, this.primary = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: primary ? AppTheme.green600 : AppTheme.surface,
          border: Border.all(color: primary ? AppTheme.green600 : AppTheme.border),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, color: primary ? Colors.white : AppTheme.text2)),
      ),
    );
  }
}

class _DistrictCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final districts = DistrictProgress.mock();
    return SectionCard(
      title: 'District Distribution Progress',
      action: TextButton(onPressed: () {}, child: const Text('View all →', style: TextStyle(fontSize: 11, color: AppTheme.green600))),
      child: Column(
        children: districts.map((d) {
          final color = switch (d.status) {
            'on_track' => AppTheme.green400,
            'delayed'  => AppTheme.amber400,
            _          => AppTheme.coral400,
          };
          return ProgressRow(
            label: d.name, pct: d.pct, color: color,
            trailing: StatusBadge(status: d.status),
          );
        }).toList(),
      ),
    );
  }
}

class _MapCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'GPS Distribution Map',
      child: Container(
        height: 160,
        decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.green200)),
        child: Stack(children: [
          _dot(left: .52, top: .35, size: 22, color: AppTheme.green400),
          _lbl('Lilongwe', left: .52, top: .15),
          _dot(left: .58, top: .68, size: 16, color: AppTheme.green200),
          _lbl('Blantyre', left: .62, top: .74),
          _dot(left: .40, top: .15, size: 12, color: AppTheme.amber400),
          _lbl('Mzuzu', left: .22, top: .10),
          _dot(left: .62, top: .55, size: 14, color: AppTheme.green200),
          _lbl('Zomba', left: .66, top: .60),
          _dot(left: .44, top: .28, size: 10, color: AppTheme.coral400),
          _lbl('Kasungu ⚠', left: .28, top: .28, color: AppTheme.coral600),
          Positioned(bottom: 8, left: 8, child: Row(children: [
            _legend('High', AppTheme.green400),
            const SizedBox(width: 8),
            _legend('Medium', AppTheme.amber400),
            const SizedBox(width: 8),
            _legend('Critical', AppTheme.coral400),
          ])),
        ]),
      ),
    );
  }

  Widget _dot({required double left, required double top, required double size, required Color color}) {
    return Positioned(
      left: null, top: null,
      child: FractionallySizedBox(
        widthFactor: left, heightFactor: top,
        child: Align(alignment: Alignment.bottomRight,
          child: Container(width: size, height: size,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle))),
      ),
    );
  }

  Widget _lbl(String text, {required double left, required double top, Color color = AppTheme.green600}) {
    return Positioned(
      left: null, top: null,
      child: FractionallySizedBox(
        widthFactor: left, heightFactor: top,
        child: Align(alignment: Alignment.bottomRight,
          child: Text(text, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: color))),
      ),
    );
  }

  Widget _legend(String label, Color color) {
    return Row(children: [
      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 3),
      Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.text2)),
    ]);
  }
}

class _InputTargetsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final targets = InputTarget.mock();
    return SectionCard(
      title: 'Input Target Progress',
      child: Column(
        children: targets.map((t) {
          final color = t.pct >= .75 ? AppTheme.green400 : t.pct >= .55 ? AppTheme.amber400 : AppTheme.coral400;
          return ProgressRow(
            label: t.name,
            pct: t.pct,
            color: color,
            trailing: Text('${t.distributed.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} / ${t.target.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} ${t.unit}',
                style: const TextStyle(fontSize: 10, color: AppTheme.text2)),
          );
        }).toList(),
      ),
    );
  }
}

class _RecentRegistrationsCard extends StatelessWidget {
  final ValueChanged<String> onNav;
  const _RecentRegistrationsCard({required this.onNav});

  @override
  Widget build(BuildContext context) {
    final farmers = FarmerRecord.mock().take(5).toList();
    return SectionCard(
      title: 'Recent Registrations',
      action: TextButton(onPressed: () => onNav('registry'),
          child: const Text('Registry →', style: TextStyle(fontSize: 11, color: AppTheme.green600))),
      child: Table(
        columnWidths: const {0: FlexColumnWidth(1.2), 1: FlexColumnWidth(1.5), 2: FlexColumnWidth(1.2), 3: FlexColumnWidth(1), 4: FlexColumnWidth(1)},
        children: [
          _headerRow(['Farmer ID', 'Name', 'District', 'NID', 'Status']),
          ...farmers.map((f) => TableRow(children: [
            _cell(f.id, mono: true),
            _cell(f.name),
            _cell(f.district),
            _cell(f.nid, mono: true),
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: StatusBadge(status: f.status)),
          ])),
        ],
      ),
    );
  }

  TableRow _headerRow(List<String> cols) => TableRow(
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
    children: cols.map((c) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(c.toUpperCase(), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600,
          letterSpacing: .08, color: AppTheme.text3)),
    )).toList(),
  );

  Widget _cell(String v, {bool mono = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(v, style: TextStyle(fontSize: 12, color: AppTheme.text1,
        fontFamily: mono ? 'monospace' : null)),
  );
}

class _FraudSummaryCard extends StatelessWidget {
  final ValueChanged<String> onNav;
  const _FraudSummaryCard({required this.onNav});

  @override
  Widget build(BuildContext context) {
    final alerts = FraudAlert.mock().take(3).toList();
    return SectionCard(
      title: 'Fraud Alerts',
      action: TextButton(onPressed: () => onNav('fraud'),
          child: const Text('All alerts →', style: TextStyle(fontSize: 11, color: AppTheme.green600))),
      child: Column(
        children: alerts.map((a) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: a.priority == 'high' ? AppTheme.coral50 : AppTheme.amber50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(child: Text(a.icon, style: const TextStyle(fontSize: 14))),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.title, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text('${a.description} · ${a.district}', style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
              const SizedBox(height: 3),
              Row(children: [
                Text(a.meta, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
                const SizedBox(width: 6),
                StatusBadge(status: a.priority),
              ]),
            ])),
          ]),
        )).toList(),
      ),
    );
  }
}
