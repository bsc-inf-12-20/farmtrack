import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class _Report {
  final String title, description, type, date, size;
  const _Report({required this.title, required this.description, required this.type, required this.date, required this.size});
}

final _mockReports = [
  const _Report(title:'Season 2024/25 Q1 Summary',      description:'National overview of registrations, distributions and redemptions', type:'PDF',  date:'Mar 15, 2025', size:'2.4 MB'),
  const _Report(title:'District Distribution Report',    description:'Per-district breakdown of input allocation and delivery status',    type:'XLSX', date:'Mar 10, 2025', size:'1.1 MB'),
  const _Report(title:'Fraud & Compliance Report',       description:'All fraud flags, resolutions and audit trail for Q1',              type:'PDF',  date:'Mar 5, 2025',  size:'890 KB'),
  const _Report(title:'Farmer Registry Export',          description:'Full export of registered farmers with NID verification status',   type:'CSV',  date:'Mar 1, 2025',  size:'5.2 MB'),
  const _Report(title:'Agro-Dealer Performance',         description:'Dealer quota utilisation, redemption rates and flags',             type:'XLSX', date:'Feb 28, 2025', size:'780 KB'),
  const _Report(title:'Season 2023/24 Final Report',     description:'End-of-season national summary and lessons learned',              type:'PDF',  date:'Jun 30, 2024', size:'4.1 MB'),
];

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      TopBar(
        title: 'Reports',
        breadcrumb: 'Compliance · Reports',
        actions: [
          _TbBtn(label: '+ Generate Report', primary: true, onTap: () => _showGenerateDialog(context)),
        ],
      ),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Quick generate cards
          Row(children: [
            Expanded(child: _QuickCard(icon: Icons.summarize_outlined,    label: 'Season Summary',      color: AppTheme.green600,  onTap: () {})),
            const SizedBox(width: 10),
            Expanded(child: _QuickCard(icon: Icons.map_outlined,          label: 'District Report',     color: AppTheme.teal400,   onTap: () {})),
            const SizedBox(width: 10),
            Expanded(child: _QuickCard(icon: Icons.warning_amber_rounded, label: 'Fraud Report',        color: AppTheme.coral400,  onTap: () {})),
            const SizedBox(width: 10),
            Expanded(child: _QuickCard(icon: Icons.people_outline,        label: 'Farmer Export',       color: AppTheme.blue400,   onTap: () {})),
          ]),
          const SizedBox(height: 20),
          SectionCard(
            title: 'Recent Reports',
            child: Column(children: _mockReports.map((r) => _ReportRow(report: r)).toList()),
          ),
        ]),
      )),
    ]);
  }

  void _showGenerateDialog(BuildContext context) {
    showDialog(context: context, builder: (_) => AlertDialog(
      title: const Text('Generate Report'),
      content: SizedBox(width: 400, child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Select report type and date range:'),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          hint: const Text('Report Type'),
          items: ['Season Summary','District Report','Fraud Report','Farmer Export']
              .map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
          onChanged: (_) {},
          decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(7))),
        ),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.green600, foregroundColor: Colors.white),
          child: const Text('Generate'),
        ),
      ],
    ));
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickCard({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(width: 36, height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: .1), borderRadius: BorderRadius.circular(9)),
              child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
          Icon(Icons.download_outlined, size: 16, color: color),
        ]),
      ),
    ),
  );
}

class _ReportRow extends StatelessWidget {
  final _Report report;
  const _ReportRow({required this.report});

  Color get _typeColor => switch (report.type) {
    'PDF'  => AppTheme.coral400,
    'XLSX' => AppTheme.green600,
    'CSV'  => AppTheme.blue400,
    _      => AppTheme.text2,
  };

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: _typeColor.withValues(alpha: .1), borderRadius: BorderRadius.circular(8)),
        child: Center(child: Text(report.type, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: _typeColor))),
      ),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(report.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        Text(report.description, style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(report.date, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
        Text(report.size, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
      ]),
      const SizedBox(width: 12),
      IconButton(icon: const Icon(Icons.download_outlined, size: 18, color: AppTheme.green600), onPressed: () {}),
    ]),
  );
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
