import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class _DealerRecord {
  final String id, name, district, location, phone, status;
  final int couponsProcessed, quota;
  const _DealerRecord({required this.id, required this.name, required this.district,
      required this.location, required this.phone, required this.status,
      required this.couponsProcessed, required this.quota});
  double get utilisation => couponsProcessed / quota;
}

final _mockDealers = [
  const _DealerRecord(id:'MZ-0041', name:'Zomba Agro Supplies',    district:'Zomba',    location:'Zomba Market, Shop 4',  phone:'+265 888 001 234', status:'active',    couponsProcessed:1240, quota:1500),
  const _DealerRecord(id:'MZ-0042', name:'Chikwawa Inputs Ltd',    district:'Chikwawa', location:'Chikwawa Boma',          phone:'+265 888 005 678', status:'active',    couponsProcessed:890,  quota:1200),
  const _DealerRecord(id:'MZ-0043', name:'Southern Agro Centre',   district:'Blantyre', location:'Blantyre Road',          phone:'+265 888 009 012', status:'active',    couponsProcessed:2100, quota:2500),
  const _DealerRecord(id:'MZ-0044', name:'Mzuzu Farm Supplies',    district:'Mzuzu',    location:'Mzuzu City Centre',      phone:'+265 888 013 456', status:'flagged',   couponsProcessed:3400, quota:1000),
  const _DealerRecord(id:'MZ-0045', name:'Kasungu Agro Hub',       district:'Kasungu',  location:'Kasungu Boma',           phone:'+265 888 017 890', status:'suspended', couponsProcessed:0,    quota:800),
  const _DealerRecord(id:'MZ-0046', name:'Lilongwe Farm Depot',    district:'Lilongwe', location:'Area 25, Lilongwe',      phone:'+265 888 021 234', status:'active',    couponsProcessed:3100, quota:4000),
];

class DealersAdminScreen extends StatefulWidget {
  const DealersAdminScreen({super.key});
  @override
  State<DealersAdminScreen> createState() => _DealersAdminScreenState();
}

class _DealersAdminScreenState extends State<DealersAdminScreen> {
  String _search = '';

  List<_DealerRecord> get _filtered => _mockDealers.where((d) {
    final q = _search.toLowerCase();
    return q.isEmpty || d.name.toLowerCase().contains(q) || d.district.toLowerCase().contains(q) || d.id.toLowerCase().contains(q);
  }).toList();

  @override
  Widget build(BuildContext context) {
    final active    = _mockDealers.where((d) => d.status == 'active').length;
    final flagged   = _mockDealers.where((d) => d.status == 'flagged').length;
    final suspended = _mockDealers.where((d) => d.status == 'suspended').length;

    return Column(children: [
      TopBar(
        title: 'Agro-Dealers',
        breadcrumb: 'Distribution · Agro-Dealers',
        actions: [
          _TbBtn(label: '+ Add Dealer', primary: true, onTap: () => _showAddDialog(context)),
        ],
      ),
      Expanded(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: [
            Expanded(child: MetricCard(label: 'Total Dealers',  value: '${_mockDealers.length}', sub: 'Registered nationwide', accent: AppTheme.green400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Active',         value: '$active',    sub: 'Currently operating',  accent: AppTheme.teal400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Flagged',        value: '$flagged',   sub: 'Quota violations',     accent: AppTheme.amber400, subUp: false)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Suspended',      value: '$suspended', sub: 'Pending investigation',accent: AppTheme.coral400, subUp: false)),
          ]),
          const SizedBox(height: 14),
          Expanded(child: Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                Expanded(child: TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Search dealers...',
                    prefixIcon: const Icon(Icons.search, size: 16),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
                  ),
                )),
              ]),
              const SizedBox(height: 14),
              Expanded(child: DataTable2(
                columnSpacing: 16,
                headingRowColor: WidgetStateProperty.all(AppTheme.gray50),
                headingTextStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .08, color: AppTheme.text3),
                dataTextStyle: const TextStyle(fontSize: 12.5, color: AppTheme.text1),
                columns: const [
                  DataColumn2(label: Text('DEALER ID'),   size: ColumnSize.S),
                  DataColumn2(label: Text('NAME'),         size: ColumnSize.L),
                  DataColumn2(label: Text('DISTRICT'),     size: ColumnSize.M),
                  DataColumn2(label: Text('PHONE'),        size: ColumnSize.M),
                  DataColumn2(label: Text('UTILISATION'),  size: ColumnSize.L),
                  DataColumn2(label: Text('STATUS'),       size: ColumnSize.S),
                  DataColumn2(label: Text('ACTIONS'),      size: ColumnSize.S),
                ],
                rows: _filtered.map((d) => DataRow2(cells: [
                  DataCell(Text(d.id, style: const TextStyle(fontFamily: 'monospace', fontSize: 11))),
                  DataCell(Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(d.name),
                    Text(d.location, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
                  ])),
                  DataCell(Text(d.district)),
                  DataCell(Text(d.phone, style: const TextStyle(fontSize: 11))),
                  DataCell(Row(children: [
                    Expanded(child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: d.utilisation.clamp(0, 1),
                        minHeight: 5,
                        backgroundColor: AppTheme.gray50,
                        valueColor: AlwaysStoppedAnimation(
                          d.utilisation > 1 ? AppTheme.coral400 : d.utilisation > .8 ? AppTheme.amber400 : AppTheme.green400,
                        ),
                      ),
                    )),
                    const SizedBox(width: 8),
                    Text('${d.couponsProcessed}/${d.quota}', style: const TextStyle(fontSize: 10, color: AppTheme.text2)),
                  ])),
                  DataCell(StatusBadge(status: d.status)),
                  DataCell(Row(children: [
                    IconButton(icon: const Icon(Icons.visibility_outlined, size: 15), onPressed: () {}, tooltip: 'View'),
                    IconButton(icon: const Icon(Icons.block_outlined, size: 15, color: AppTheme.coral400), onPressed: () {}, tooltip: 'Suspend'),
                  ])),
                ])).toList(),
              )),
            ]),
          ))),
        ]),
      )),
    ]);
  }

  void _showAddDialog(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Add Agro-Dealer'),
      content: const SizedBox(width: 400, child: Text('Dealer registration form goes here.')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.green600, foregroundColor: Colors.white),
          child: const Text('Add'),
        ),
      ],
    ));
  }
}

class _TbBtn extends StatelessWidget {
  final String label;
  final bool primary;
  final VoidCallback onTap;
  const _TbBtn({required this.label, this.primary = false, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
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
