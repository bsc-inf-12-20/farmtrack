import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class PlaceholderScreen extends StatelessWidget {
  final String title, breadcrumb;
  const PlaceholderScreen({super.key, required this.title, required this.breadcrumb});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      TopBar(title: title, breadcrumb: breadcrumb),
      Expanded(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 56, height: 56,
          decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(14)),
          child: const Icon(Icons.construction_rounded, color: AppTheme.green600, size: 28),
        ),
        const SizedBox(height: 14),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text('This screen is under construction.', style: TextStyle(fontSize: 13, color: AppTheme.text2)),
      ]))),
    ]);
  }
}
