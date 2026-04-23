import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Metric card ──────────────────────────────────────────────────────────────
class MetricCard extends StatelessWidget {
  final String label, value, sub;
  final Color accent;
  final bool subUp;
  const MetricCard({super.key, required this.label, required this.value,
      required this.sub, required this.accent, this.subUp = true});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Stack(children: [
        Positioned(left: 0, top: 0, bottom: 0,
          child: Container(width: 3, decoration: BoxDecoration(
            color: accent, borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12), bottomLeft: Radius.circular(12))))),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.text3, fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700,
                color: AppTheme.text1, letterSpacing: -.5)),
            const SizedBox(height: 5),
            Text(sub, style: TextStyle(fontSize: 11,
                color: subUp ? AppTheme.green600 : AppTheme.coral600)),
          ]),
        ),
      ]),
    );
  }
}

// ── Status badge ─────────────────────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (bg, fg, label) = switch (status) {
      'verified'  => (AppTheme.green50,  AppTheme.green600,  'Verified'),
      'pending'   => (AppTheme.amber50,  AppTheme.amber600,  'Pending'),
      'flagged'   => (AppTheme.coral50,  AppTheme.coral600,  'Flagged'),
      'on_track'  => (AppTheme.green50,  AppTheme.green600,  'On track'),
      'delayed'   => (AppTheme.amber50,  AppTheme.amber600,  'Delayed'),
      'critical'  => (AppTheme.coral50,  AppTheme.coral600,  'Critical'),
      'high'      => (AppTheme.coral50,  AppTheme.coral600,  'High'),
      'medium'    => (AppTheme.amber50,  AppTheme.amber600,  'Medium'),
      'create'    => (AppTheme.green50,  AppTheme.green600,  'Create'),
      'update'    => (AppTheme.blue50,   AppTheme.blue400,   'Update'),
      'export'    => (AppTheme.amber50,  AppTheme.amber600,  'Export'),
      _           => (AppTheme.gray50,   AppTheme.text2,     status),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg)),
    );
  }
}

// ── Section card ─────────────────────────────────────────────────────────────
class SectionCard extends StatelessWidget {
  final String title;
  final Widget? action;
  final Widget child;
  const SectionCard({super.key, required this.title, this.action, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.text1)),
            if (action != null) action!,
          ]),
          const SizedBox(height: 14),
          child,
        ]),
      ),
    );
  }
}

// ── Progress bar row ─────────────────────────────────────────────────────────
class ProgressRow extends StatelessWidget {
  final String label;
  final double pct;
  final Color color;
  final Widget? trailing;
  const ProgressRow({super.key, required this.label, required this.pct,
      required this.color, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        SizedBox(width: 90, child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.text1))),
        Expanded(child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LinearProgressIndicator(
            value: pct, minHeight: 5,
            backgroundColor: AppTheme.gray50,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        )),
        const SizedBox(width: 10),
        SizedBox(width: 36, child: Text('${(pct * 100).round()}%',
            style: const TextStyle(fontSize: 11, color: AppTheme.text2, fontFamily: 'monospace'))),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

// ── Top bar ──────────────────────────────────────────────────────────────────
class TopBar extends StatelessWidget {
  final String title, breadcrumb;
  final List<Widget> actions;
  const TopBar({super.key, required this.title, required this.breadcrumb, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      child: Row(children: [
        Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.text1)),
          Text(breadcrumb, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
        ]),
        const Spacer(),
        ...actions,
      ]),
    );
  }
}
