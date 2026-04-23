import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../models/data.dart';
import '../widgets/shared.dart';

class DistributionScreen extends StatelessWidget {
  const DistributionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final districts = DistrictProgress.mock();
    final targets = InputTarget.mock();
    return Column(children: [
      const TopBar(title: 'Input Tracking', breadcrumb: 'Distribution · Input Tracking'),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: const [
            Expanded(child: MetricCard(label: 'Total Distributed', value: '123,440 t', sub: '68% of target', accent: AppTheme.green400, subUp: false)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Districts On Track', value: '4 / 8', sub: '50% on schedule', accent: AppTheme.teal400, subUp: false)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Coupons Issued', value: '847,302', sub: '↑ 12,450 this week', accent: AppTheme.amber400)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Pending Delivery', value: '58,060 t', sub: 'Awaiting dispatch', accent: AppTheme.coral400, subUp: false)),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 3, child: SectionCard(
              title: 'District Progress',
              child: Column(children: districts.map((d) {
                final color = switch (d.status) {
                  'on_track' => AppTheme.green400,
                  'delayed'  => AppTheme.amber400,
                  _          => AppTheme.coral400,
                };
                return ProgressRow(label: d.name, pct: d.pct, color: color,
                    trailing: StatusBadge(status: d.status));
              }).toList()),
            )),
            const SizedBox(width: 14),
            Expanded(flex: 2, child: SectionCard(
              title: 'Monthly Distribution',
              child: SizedBox(
                height: 200,
                child: BarChart(BarChartData(
                  barGroups: _barGroups(),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(sideTitles: SideTitles(
                      showTitles: true, reservedSize: 22,
                      getTitlesWidget: (v, _) => Text(
                        ['Oct','Nov','Dec','Jan','Feb','Mar'][v.toInt()],
                        style: const TextStyle(fontSize: 9, color: AppTheme.text3),
                      ),
                    )),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                )),
              ),
            )),
          ]),
          const SizedBox(height: 14),
          SectionCard(
            title: 'Input Targets',
            child: Column(children: targets.map((t) {
              final color = t.pct >= .75 ? AppTheme.green400 : t.pct >= .55 ? AppTheme.amber400 : AppTheme.coral400;
              return ProgressRow(label: t.name, pct: t.pct, color: color,
                  trailing: Text('${t.distributed} / ${t.target} ${t.unit}',
                      style: const TextStyle(fontSize: 11, color: AppTheme.text2)));
            }).toList()),
          ),
        ]),
      )),
    ]);
  }

  List<BarChartGroupData> _barGroups() {
    final vals = [18000.0, 24000.0, 31000.0, 28000.0, 22000.0, 23440.0];
    return vals.asMap().entries.map((e) => BarChartGroupData(
      x: e.key,
      barRods: [BarChartRodData(
        toY: e.value / 1000,
        color: AppTheme.green400,
        width: 18,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      )],
    )).toList();
  }
}
