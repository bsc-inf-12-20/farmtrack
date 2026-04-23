import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class _CouponRecord {
  final String code, farmerId, farmerName, inputType, quantity, district, status;
  const _CouponRecord({required this.code, required this.farmerId, required this.farmerName,
      required this.inputType, required this.quantity, required this.district, required this.status});
}

final _mockCoupons = [
  const _CouponRecord(code:'FT-C9812', farmerId:'FT-204812', farmerName:'Agnes Phiri',   inputType:'Urea Fertilizer',  quantity:'50 kg', district:'Zomba',    status:'redeemed'),
  const _CouponRecord(code:'FT-C9813', farmerId:'FT-204812', farmerName:'Agnes Phiri',   inputType:'Maize Seed',       quantity:'5 kg',  district:'Zomba',    status:'redeemed'),
  const _CouponRecord(code:'FT-C9814', farmerId:'FT-204812', farmerName:'Agnes Phiri',   inputType:'CAN Fertilizer',   quantity:'50 kg', district:'Zomba',    status:'issued'),
  const _CouponRecord(code:'FT-C9801', farmerId:'FT-204799', farmerName:'John Banda',    inputType:'Urea Fertilizer',  quantity:'50 kg', district:'Lilongwe', status:'issued'),
  const _CouponRecord(code:'FT-C9800', farmerId:'FT-204799', farmerName:'John Banda',    inputType:'Maize Seed',       quantity:'5 kg',  district:'Lilongwe', status:'redeemed'),
  const _CouponRecord(code:'FT-C9790', farmerId:'FT-204754', farmerName:'Mary Tembo',    inputType:'Urea Fertilizer',  quantity:'50 kg', district:'Mzuzu',    status:'pending'),
  const _CouponRecord(code:'FT-C9780', farmerId:'FT-204731', farmerName:'Peter Chirwa',  inputType:'Urea Fertilizer',  quantity:'50 kg', district:'Kasungu',  status:'blocked'),
  const _CouponRecord(code:'FT-C9770', farmerId:'FT-204720', farmerName:'Grace Mbewe',   inputType:'CAN Fertilizer',   quantity:'50 kg', district:'Salima',   status:'issued'),
];

class CouponsAdminScreen extends StatefulWidget {
  const CouponsAdminScreen({super.key});
  @override
  State<CouponsAdminScreen> createState() => _CouponsAdminScreenState();
}

class _CouponsAdminScreenState extends State<CouponsAdminScreen> {
  String _search = '';
  String _filter = 'all';

  List<_CouponRecord> get _filtered => _mockCoupons.where((c) {
    final q = _search.toLowerCase();
    final matchSearch = q.isEmpty || c.code.toLowerCase().contains(q) ||
        c.farmerName.toLowerCase().contains(q) || c.farmerId.toLowerCase().contains(q);
    final matchFilter = _filter == 'all' || c.status == _filter;
    return matchSearch && matchFilter;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final coupons = _filtered;
    final issued   = _mockCoupons.where((c) => c.status == 'issued').length;
    final redeemed = _mockCoupons.where((c) => c.status == 'redeemed').length;
    final blocked  = _mockCoupons.where((c) => c.status == 'blocked').length;

    return Column(children: [
      TopBar(
        title: 'QR Coupons',
        breadcrumb: 'Farmers · QR Coupons',
        actions: [
          _TbBtn(label: '+ Issue Coupons', primary: true, onTap: () => _showIssueDialog(context)),
        ],
      ),
      Expanded(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: [
            Expanded(child: MetricCard(label: 'Total Issued',   value: '${_mockCoupons.length}', sub: 'This season',          accent: AppTheme.green400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Redeemed',       value: '$redeemed', sub: '${(redeemed/_mockCoupons.length*100).round()}% rate', accent: AppTheme.teal400)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Pending',        value: '$issued',   sub: 'Awaiting redemption',  accent: AppTheme.amber400, subUp: false)),
            const SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Blocked',        value: '$blocked',  sub: 'Fraud / out-of-zone',  accent: AppTheme.coral400, subUp: false)),
          ]),
          const SizedBox(height: 14),
          Expanded(child: Card(child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              Row(children: [
                Expanded(child: _searchField()),
                const SizedBox(width: 10),
                ..._filterChips(),
              ]),
              const SizedBox(height: 14),
              Expanded(child: DataTable2(
                columnSpacing: 16,
                headingRowColor: WidgetStateProperty.all(AppTheme.gray50),
                headingTextStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .08, color: AppTheme.text3),
                dataTextStyle: const TextStyle(fontSize: 12.5, color: AppTheme.text1),
                columns: const [
                  DataColumn2(label: Text('COUPON CODE'), size: ColumnSize.M),
                  DataColumn2(label: Text('FARMER'),      size: ColumnSize.L),
                  DataColumn2(label: Text('INPUT TYPE'),  size: ColumnSize.L),
                  DataColumn2(label: Text('QTY'),         size: ColumnSize.S),
                  DataColumn2(label: Text('DISTRICT'),    size: ColumnSize.M),
                  DataColumn2(label: Text('STATUS'),      size: ColumnSize.S),
                ],
                rows: coupons.map((c) => DataRow2(cells: [
                  DataCell(Text(c.code, style: const TextStyle(fontFamily: 'monospace', fontSize: 11))),
                  DataCell(Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(c.farmerName, style: const TextStyle(fontSize: 12.5)),
                    Text(c.farmerId, style: const TextStyle(fontSize: 10, color: AppTheme.text3, fontFamily: 'monospace')),
                  ])),
                  DataCell(Text(c.inputType)),
                  DataCell(Text(c.quantity)),
                  DataCell(Text(c.district)),
                  DataCell(StatusBadge(status: c.status)),
                ])).toList(),
              )),
            ]),
          ))),
        ]),
      )),
    ]);
  }

  Widget _searchField() => TextField(
    onChanged: (v) => setState(() => _search = v),
    decoration: InputDecoration(
      hintText: 'Search by code, farmer or ID...',
      prefixIcon: const Icon(Icons.search, size: 16),
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
    ),
  );

  List<Widget> _filterChips() => ['all','issued','redeemed','blocked'].map((v) {
    final active = _filter == v;
    return Padding(
      padding: const EdgeInsets.only(left: 6),
      child: GestureDetector(
        onTap: () => setState(() => _filter = v),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: active ? AppTheme.green600 : AppTheme.surface,
            border: Border.all(color: active ? AppTheme.green600 : AppTheme.border),
            borderRadius: BorderRadius.circular(7),
          ),
          child: Text(v[0].toUpperCase() + v.substring(1),
              style: TextStyle(fontSize: 12, color: active ? Colors.white : AppTheme.text2)),
        ),
      ),
    );
  }).toList();

  void _showIssueDialog(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Issue Coupons'),
      content: const SizedBox(width: 400, child: Text('Select farmers and input types to generate QR coupons. Coupons will be sent via SMS.')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.green600, foregroundColor: Colors.white),
          child: const Text('Issue'),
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
