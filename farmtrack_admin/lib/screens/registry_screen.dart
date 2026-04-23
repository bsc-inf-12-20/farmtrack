import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import '../theme/app_theme.dart';
import '../models/data.dart';
import '../widgets/shared.dart';

class RegistryScreen extends StatefulWidget {
  const RegistryScreen({super.key});
  @override
  State<RegistryScreen> createState() => _RegistryScreenState();
}

class _RegistryScreenState extends State<RegistryScreen> {
  String _search = '';
  String _filterStatus = 'all';

  List<FarmerRecord> get _filtered {
    return FarmerRecord.mock().where((f) {
      final matchSearch = _search.isEmpty ||
          f.name.toLowerCase().contains(_search.toLowerCase()) ||
          f.id.toLowerCase().contains(_search.toLowerCase()) ||
          f.district.toLowerCase().contains(_search.toLowerCase());
      final matchStatus = _filterStatus == 'all' || f.status == _filterStatus;
      return matchSearch && matchStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final farmers = _filtered;
    return Column(children: [
      const TopBar(title: 'Farmer Registry', breadcrumb: 'Farmers · Registry'),
      Expanded(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              // Toolbar
              Row(children: [
                Expanded(child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search by name, ID or district...',
                    prefixIcon: const Icon(Icons.search, size: 16),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
                  ),
                )),
                const SizedBox(width: 10),
                _FilterChip(label: 'All',      value: 'all',      current: _filterStatus, onTap: (v) => setState(() => _filterStatus = v)),
                const SizedBox(width: 6),
                _FilterChip(label: 'Verified', value: 'verified', current: _filterStatus, onTap: (v) => setState(() => _filterStatus = v)),
                const SizedBox(width: 6),
                _FilterChip(label: 'Pending',  value: 'pending',  current: _filterStatus, onTap: (v) => setState(() => _filterStatus = v)),
                const SizedBox(width: 6),
                _FilterChip(label: 'Flagged',  value: 'flagged',  current: _filterStatus, onTap: (v) => setState(() => _filterStatus = v)),
              ]),
              const SizedBox(height: 14),
              Expanded(child: DataTable2(
                columnSpacing: 16,
                headingRowColor: WidgetStateProperty.all(AppTheme.gray50),
                headingTextStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                    letterSpacing: .08, color: AppTheme.text3),
                dataTextStyle: const TextStyle(fontSize: 12.5, color: AppTheme.text1),
                dividerThickness: 1,
                columns: const [
                  DataColumn2(label: Text('FARMER ID'),  size: ColumnSize.S),
                  DataColumn2(label: Text('NAME'),        size: ColumnSize.L),
                  DataColumn2(label: Text('DISTRICT'),    size: ColumnSize.M),
                  DataColumn2(label: Text('NID'),         size: ColumnSize.M),
                  DataColumn2(label: Text('STATUS'),      size: ColumnSize.S),
                  DataColumn2(label: Text('ACTIONS'),     size: ColumnSize.S),
                ],
                rows: farmers.map((f) => DataRow2(cells: [
                  DataCell(Text(f.id, style: const TextStyle(fontFamily: 'monospace', fontSize: 11, color: AppTheme.text2))),
                  DataCell(Text(f.name)),
                  DataCell(Text(f.district)),
                  DataCell(Text(f.nid, style: const TextStyle(fontFamily: 'monospace', fontSize: 11))),
                  DataCell(StatusBadge(status: f.status)),
                  DataCell(Row(children: [
                    IconButton(icon: const Icon(Icons.visibility_outlined, size: 15), onPressed: () => _showDetail(context, f), tooltip: 'View'),
                    IconButton(icon: const Icon(Icons.edit_outlined, size: 15), onPressed: () {}, tooltip: 'Edit'),
                  ])),
                ])).toList(),
              )),
            ]),
          ),
        ),
      )),
    ]);
  }

  void _showDetail(BuildContext context, FarmerRecord f) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text(f.name),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        _row('Farmer ID', f.id),
        _row('District', f.district),
        _row('NID', f.nid),
        _row('Status', f.status),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
    ));
  }

  Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      SizedBox(width: 90, child: Text(k, style: const TextStyle(fontSize: 12, color: AppTheme.text2))),
      Text(v, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}

class _FilterChip extends StatelessWidget {
  final String label, value, current;
  final ValueChanged<String> onTap;
  const _FilterChip({required this.label, required this.value, required this.current, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final active = value == current;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppTheme.green600 : AppTheme.surface,
          border: Border.all(color: active ? AppTheme.green600 : AppTheme.border),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Text(label, style: TextStyle(fontSize: 12, color: active ? Colors.white : AppTheme.text2)),
      ),
    );
  }
}
