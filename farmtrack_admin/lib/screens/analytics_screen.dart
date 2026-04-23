import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const TopBar(title: 'Analytics', breadcrumb: 'Overview · Analytics'),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          Row(children: const [
            Expanded(child: MetricCard(label: 'Total Beneficiaries', value: '614,881', sub: '↑ 8.4% vs last season', accent: AppTheme.green400)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Avg. Farm Size', value: '1.2 ha', sub: 'Smallholder majority', accent: AppTheme.teal400)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Redemption Rate', value: '72.6%', sub: '↑ 4.1% vs last season', accent: AppTheme.amber400)),
            SizedBox(width: 10),
            Expanded(child: MetricCard(label: 'Subsidy Value', value: 'MK 4.2B', sub: 'Total disbursed', accent: AppTheme.blue400)),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(flex: 3, child: SectionCard(
              title: 'Registrations Over Time',
              child: SizedBox(height: 200, child: LineChart(_registrationChart())),
            )),
            const SizedBox(width: 14),
            Expanded(flex: 2, child: SectionCard(
              title: 'Gender Distribution',
              child: SizedBox(height: 200, child: PieChart(_genderChart())),
            )),
          ]),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: SectionCard(
              title: 'Redemption by District',
              child: Column(children: [
                _distRow('Lilongwe', .92, AppTheme.green400),
                _distRow('Blantyre', .84, AppTheme.green400),
                _distRow('Zomba',    .77, AppTheme.green200),
                _distRow('Mzuzu',    .61, AppTheme.amber400),
                _distRow('Kasungu',  .43, AppTheme.coral400),
                _distRow('Salima',   .58, AppTheme.amber400),
              ]),
            )),
            const SizedBox(width: 14),
            Expanded(child: SectionCard(
              title: 'Input Type Breakdown',
              child: SizedBox(height: 220, child: BarChart(_inputBreakdown())),
            )),
          ]),
        ]),
      )),
    ]);
  }

  Widget _distRow(String name, double pct, Color color) => ProgressRow(
    label: name, pct: pct, color: color,
    trailing: Text('${(pct * 100).round()}%', style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
  );

  LineChartData _registrationChart() => LineChartData(
    gridData: FlGridData(show: true, drawVerticalLine: false,
        getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.border, strokeWidth: 1)),
    titlesData: FlTitlesData(
      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 22,
          getTitlesWidget: (v, _) => Text(['Oct','Nov','Dec','Jan','Feb','Mar'][v.toInt()],
              style: const TextStyle(fontSize: 9, color: AppTheme.text3)))),
      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40,
          getTitlesWidget: (v, _) => Text('${v.toInt()}k', style: const TextStyle(fontSize: 9, color: AppTheme.text3)))),
      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
    ),
    borderData: FlBorderData(show: false),
    lineBarsData: [LineChartBarData(
      spots: const [FlSpot(0,120), FlSpot(1,145), FlSpot(2,160), FlSpot(3,175), FlSpot(4,190), FlSpot(5,210)],
      isCurved: true, color: AppTheme.green600, barWidth: 2.5,
      belowBarData: BarAreaData(show: true, color: AppTheme.green600.withValues(alpha: .08)),
      dotData: FlDotData(show: false),
    )],
  );

  PieChartData _genderChart() => PieChartData(
    sectionsSpace: 2,
    centerSpaceRadius: 50,
    sections: [
      PieChartSectionData(value: 58, color: AppTheme.green600, title: '58%\nMale',
          titleStyle: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600), radius: 50),
      PieChartSectionData(value: 42, color: AppTheme.teal400, title: '42%\nFemale',
          titleStyle: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600), radius: 50),
    ],
  );

  BarChartData _inputBreakdown() => BarChartData(
    barGroups: [
      _bar(0, 68, AppTheme.green400),
      _bar(1, 81, AppTheme.teal400),
      _bar(2, 44, AppTheme.amber400),
      _bar(3, 66, AppTheme.green200),
    ],
    titlesData: FlTitlesData(
      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30,
          getTitlesWidget: (v, _) => Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(['Urea','Maize','CAN','Herb.'][v.toInt()],
                style: const TextStyle(fontSize: 9, color: AppTheme.text3)),
          ))),
      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
    ),
    gridData: FlGridData(show: false),
    borderData: FlBorderData(show: false),
  );

  BarChartGroupData _bar(int x, double y, Color color) => BarChartGroupData(x: x, barRods: [
    BarChartRodData(toY: y, color: color, width: 28,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
  ]);
}
