import 'package:flutter/material.dart';
import 'package:data_table_2/data_table_2.dart';
import '../theme/app_theme.dart';
import '../models/data.dart';
import '../widgets/shared.dart';

class AuditScreen extends StatelessWidget {
  const AuditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = AuditEntry.mock();
    return Column(children: [
      const TopBar(title: 'Audit Log', breadcrumb: 'Compliance · Audit Log'),
      Expanded(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: DataTable2(
              columnSpacing: 16,
              headingRowColor: WidgetStateProperty.all(AppTheme.gray50),
              headingTextStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700,
                  letterSpacing: .08, color: AppTheme.text3),
              dataTextStyle: const TextStyle(fontSize: 12.5, color: AppTheme.text1),
              columns: const [
                DataColumn2(label: Text('ACTION'),    size: ColumnSize.L),
                DataColumn2(label: Text('USER'),      size: ColumnSize.M),
                DataColumn2(label: Text('TARGET'),    size: ColumnSize.M),
                DataColumn2(label: Text('TIMESTAMP'), size: ColumnSize.M),
                DataColumn2(label: Text('TYPE'),      size: ColumnSize.S),
              ],
              rows: entries.map((e) => DataRow2(cells: [
                DataCell(Text(e.action)),
                DataCell(Text(e.user)),
                DataCell(Text(e.target, style: const TextStyle(fontFamily: 'monospace', fontSize: 11))),
                DataCell(Text(e.timestamp, style: const TextStyle(color: AppTheme.text2))),
                DataCell(StatusBadge(status: e.type)),
              ])).toList(),
            ),
          ),
        ),
      )),
    ]);
  }
}
