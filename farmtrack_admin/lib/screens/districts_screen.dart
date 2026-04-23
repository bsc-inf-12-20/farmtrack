import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/data.dart';
import '../widgets/shared.dart';

class DistrictsScreen extends StatefulWidget {
  const DistrictsScreen({super.key});
  @override
  State<DistrictsScreen> createState() => _DistrictsScreenState();
}

class _DistrictsScreenState extends State<DistrictsScreen> {
  String _search = '';
  String _filter = 'all';
  DistrictDetail? _selected;

  List<DistrictDetail> get _filtered => DistrictDetail.mock().where((d) {
    final q = _search.toLowerCase();
    final matchSearch = q.isEmpty ||
        d.name.toLowerCase().contains(q) ||
        d.region.toLowerCase().contains(q) ||
        d.officer.toLowerCase().contains(q);
    final matchFilter = _filter == 'all' || d.status == _filter;
    return matchSearch && matchFilter;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final districts = _filtered;
    final onTrack  = DistrictDetail.mock().where((d) => d.status == 'on_track').length;
    final delayed  = DistrictDetail.mock().where((d) => d.status == 'delayed').length;
    final critical = DistrictDetail.mock().where((d) => d.status == 'critical').length;

    return Column(children: [
      const TopBar(title: 'Districts', breadcrumb: 'FarmTrack Malawi · Districts'),
      Expanded(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Summary metrics
          Row(children: [
            Expanded(child: MetricCard(label: 'Total Districts', value: '${DistrictDetail.mock().length}', sub: 'Nationwide coverage', accent: AppTheme.green400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'On Track', value: '$onTrack', sub: 'Meeting targets', accent: AppTheme.teal400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Delayed', value: '$delayed', sub: 'Below schedule', accent: AppTheme.amber400, subUp: false)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Critical', value: '$critical', sub: 'Needs intervention', accent: AppTheme.coral400, subUp: false)),
          ]),
          const SizedBox(height: 14),
          Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // District list
            Expanded(flex: 3, child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  // Toolbar
                  Row(children: [
                    Expanded(child: TextField(
                      onChanged: (v) => setState(() { _search = v; _selected = null; }),
                      decoration: InputDecoration(
                        hintText: 'Search districts...',
                        prefixIcon: const Icon(Icons.search, size: 16),
                        contentPadding: const EdgeInsets.symmetric(vertical: 8),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
                      ),
                    )),
                    const SizedBox(width: 10),
                    ..._filterChips(),
                  ]),
                  const SizedBox(height: 14),
                  // Header row
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: AppTheme.gray50, borderRadius: BorderRadius.circular(6)),
                    child: const Row(children: [
                      Expanded(flex: 3, child: Text('DISTRICT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08))),
                      Expanded(flex: 2, child: Text('OFFICER', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08))),
                      Expanded(flex: 2, child: Text('FARMERS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08))),
                      Expanded(flex: 3, child: Text('DISTRIBUTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08))),
                      Expanded(flex: 1, child: Text('STATUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08))),
                    ]),
                  ),
                  const SizedBox(height: 4),
                  Expanded(child: ListView.builder(
                    itemCount: districts.length,
                    itemBuilder: (_, i) => _DistrictRow(
                      district: districts[i],
                      selected: _selected?.name == districts[i].name,
                      onTap: () => setState(() => _selected = districts[i]),
                    ),
                  )),
                ]),
              ),
            )),
            const SizedBox(width: 14),
            // Detail panel
            Expanded(flex: 2, child: _selected == null
                ? _EmptyDetail()
                : _DetailPanel(district: _selected!)),
          ])),
        ]),
      )),
    ]);
  }

  List<Widget> _filterChips() => ['all', 'on_track', 'delayed', 'critical'].map((v) {
    final active = _filter == v;
    final label = switch (v) {
      'on_track' => 'On Track',
      'delayed'  => 'Delayed',
      'critical' => 'Critical',
      _          => 'All',
    };
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: GestureDetector(
        onTap: () => setState(() { _filter = v; _selected = null; }),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active ? AppTheme.green600 : AppTheme.surface,
            border: Border.all(color: active ? AppTheme.green600 : AppTheme.border),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(label, style: TextStyle(fontSize: 12, color: active ? Colors.white : AppTheme.text2)),
        ),
      ),
    );
  }).toList();
}

class _DistrictRow extends StatelessWidget {
  final DistrictDetail district;
  final bool selected;
  final VoidCallback onTap;
  const _DistrictRow({required this.district, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final distColor = switch (district.status) {
      'on_track' => AppTheme.green400,
      'delayed'  => AppTheme.amber400,
      _          => AppTheme.coral400,
    };
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppTheme.green50 : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: selected ? Border.all(color: AppTheme.green400) : null,
        ),
        child: Row(children: [
          Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(district.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            Text(district.region, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
          ])),
          Expanded(flex: 2, child: Text(district.officer, style: const TextStyle(fontSize: 12, color: AppTheme.text2))),
          Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${(district.farmers / 1000).toStringAsFixed(1)}k', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            Text('of ${(district.target / 1000).toStringAsFixed(0)}k target', style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
          ])),
          Expanded(flex: 3, child: Row(children: [
            Expanded(child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: district.distributionPct, minHeight: 5,
                backgroundColor: AppTheme.gray50,
                valueColor: AlwaysStoppedAnimation(distColor),
              ),
            )),
            const SizedBox(width: 6),
            Text('${(district.distributionPct * 100).round()}%',
                style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
          ])),
          Expanded(flex: 1, child: StatusBadge(status: district.status)),
        ]),
      ),
    );
  }
}

class _EmptyDetail extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Card(
    child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 48, height: 48,
        decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.map_outlined, color: AppTheme.green600, size: 24),
      ),
      const SizedBox(height: 12),
      const Text('Select a district', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      const SizedBox(height: 4),
      const Text('Click a row to view details', style: TextStyle(fontSize: 12, color: AppTheme.text3)),
    ])),
  );
}

class _DetailPanel extends StatelessWidget {
  final DistrictDetail district;
  const _DetailPanel({required this.district});

  @override
  Widget build(BuildContext context) {
    final distColor = switch (district.status) {
      'on_track' => AppTheme.green400,
      'delayed'  => AppTheme.amber400,
      _          => AppTheme.coral400,
    };
    return Card(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Row(children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(11)),
              child: const Icon(Icons.map_outlined, color: AppTheme.green600, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(district.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              Text('${district.region} Region', style: const TextStyle(fontSize: 12, color: AppTheme.text3)),
            ])),
            StatusBadge(status: district.status),
          ]),
          const SizedBox(height: 18),
          const Divider(color: AppTheme.border, height: 1),
          const SizedBox(height: 14),
          // Officer info
          const Text('District Officer', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08)),
          const SizedBox(height: 8),
          Row(children: [
            CircleAvatar(
              radius: 16, backgroundColor: AppTheme.green50,
              child: Text(
                district.officer.split(' ').map((w) => w[0]).take(2).join(),
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.green600),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(district.officer, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              Text(district.phone, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
            ])),
          ]),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border, height: 1),
          const SizedBox(height: 14),
          // Farmer registration
          const Text('Farmer Registration', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08)),
          const SizedBox(height: 10),
          Row(children: [
            _Stat(label: 'Registered', value: _fmt(district.farmers), color: AppTheme.green600),
            const SizedBox(width: 8),
            _Stat(label: 'Target', value: _fmt(district.target), color: AppTheme.text2),
            const SizedBox(width: 8),
            _Stat(label: 'Rate', value: '${(district.registrationPct * 100).round()}%', color: distColor),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: district.registrationPct, minHeight: 7,
              backgroundColor: AppTheme.gray50,
              valueColor: AlwaysStoppedAnimation(distColor),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border, height: 1),
          const SizedBox(height: 14),
          // Coupon redemption
          const Text('Coupon Redemption', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08)),
          const SizedBox(height: 10),
          Row(children: [
            _Stat(label: 'Issued', value: _fmt(district.couponsIssued), color: AppTheme.text2),
            const SizedBox(width: 8),
            _Stat(label: 'Redeemed', value: _fmt(district.couponsRedeemed), color: AppTheme.teal400),
            const SizedBox(width: 8),
            _Stat(label: 'Rate', value: '${(district.redemptionPct * 100).round()}%', color: AppTheme.teal400),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: district.redemptionPct, minHeight: 7,
              backgroundColor: AppTheme.gray50,
              valueColor: const AlwaysStoppedAnimation(AppTheme.teal400),
            ),
          ),
          const SizedBox(height: 16),
          const Divider(color: AppTheme.border, height: 1),
          const SizedBox(height: 14),
          // Distribution
          const Text('Input Distribution', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.text3, letterSpacing: .08)),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: district.distributionPct, minHeight: 7,
                backgroundColor: AppTheme.gray50,
                valueColor: AlwaysStoppedAnimation(distColor),
              ),
            )),
            const SizedBox(width: 10),
            Text('${(district.distributionPct * 100).round()}%',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: distColor)),
          ]),
          const SizedBox(height: 18),
          // Actions
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.bar_chart_rounded, size: 14),
              label: const Text('View Report', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.green600,
                side: const BorderSide(color: AppTheme.green400),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            )),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.email_outlined, size: 14),
              label: const Text('Contact Officer', style: TextStyle(fontSize: 12)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.text2,
                side: const BorderSide(color: AppTheme.border),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            )),
          ]),
        ]),
      ),
    );
  }

  String _fmt(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _Stat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(color: AppTheme.bg, borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
    ]),
  ));
}
