import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/district_data.dart';

class DistrictFarmersScreen extends StatefulWidget {
  const DistrictFarmersScreen({super.key});
  @override
  State<DistrictFarmersScreen> createState() => _DistrictFarmersScreenState();
}

class _DistrictFarmersScreenState extends State<DistrictFarmersScreen> {
  String _search = '';
  String _filter = 'all';
  final _farmers = DistrictFarmer.mock();

  List<DistrictFarmer> get _filtered => _farmers.where((f) {
    final q = _search.toLowerCase();
    final matchSearch = q.isEmpty ||
        f.name.toLowerCase().contains(q) ||
        f.id.toLowerCase().contains(q) ||
        f.village.toLowerCase().contains(q);
    final matchFilter = _filter == 'all' || f.status == _filter;
    return matchSearch && matchFilter;
  }).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('District Farmers')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Column(children: [
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Search by name, ID or village...',
                prefixIcon: Icon(Icons.search, size: 18),
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: ['all', 'verified', 'pending', 'flagged'].map((v) {
                final active = _filter == v;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = v),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: active ? AppTheme.green600 : AppTheme.surface,
                        border: Border.all(color: active ? AppTheme.green600 : AppTheme.border),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(v[0].toUpperCase() + v.substring(1),
                          style: TextStyle(fontSize: 12, color: active ? Colors.white : AppTheme.text2)),
                    ),
                  ),
                );
              }).toList()),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Expanded(child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          itemCount: _filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, i) => _FarmerCard(farmer: _filtered[i]),
        )),
      ]),
    );
  }
}

class _FarmerCard extends StatelessWidget {
  final DistrictFarmer farmer;
  const _FarmerCard({required this.farmer});

  Color get _statusColor => switch (farmer.status) {
    'verified' => AppTheme.green600,
    'pending'  => AppTheme.amber600,
    _          => AppTheme.coral600,
  };

  Color get _statusBg => switch (farmer.status) {
    'verified' => AppTheme.green50,
    'pending'  => AppTheme.amber50,
    _          => AppTheme.coral50,
  };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          CircleAvatar(
            radius: 20, backgroundColor: AppTheme.green50,
            child: Text(
              farmer.name.split(' ').map((w) => w[0]).take(2).join(),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.green600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(farmer.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 2),
            Text('${farmer.village} · NID: ${farmer.nid}',
                style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
            Text(farmer.id,
                style: const TextStyle(fontSize: 10, color: AppTheme.text3, fontFamily: 'monospace')),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: _statusBg, borderRadius: BorderRadius.circular(20)),
            child: Text(
              farmer.status[0].toUpperCase() + farmer.status.substring(1),
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: _statusColor),
            ),
          ),
        ]),
      ),
    );
  }
}
