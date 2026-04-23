import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NavItem {
  final IconData icon;
  final String label;
  final String page;
  final int? badge;
  const NavItem({required this.icon, required this.label, required this.page, this.badge});
}

class Sidebar extends StatelessWidget {
  final String current;
  final ValueChanged<String> onNav;

  const Sidebar({super.key, required this.current, required this.onNav});

  static const _groups = [
    ('Overview', [
      NavItem(icon: Icons.grid_view_rounded,     label: 'Dashboard',       page: 'dashboard'),
      NavItem(icon: Icons.bar_chart_rounded,      label: 'Analytics',       page: 'analytics'),
      NavItem(icon: Icons.map_outlined,           label: 'Districts',       page: 'districts'),
    ]),
    ('Farmers', [
      NavItem(icon: Icons.people_outline,         label: 'Farmer Registry', page: 'registry'),
      NavItem(icon: Icons.person_add_outlined,    label: 'Register Farmer', page: 'register'),
      NavItem(icon: Icons.qr_code_2_rounded,      label: 'QR Coupons',      page: 'coupons'),
    ]),
    ('Distribution', [
      NavItem(icon: Icons.local_shipping_outlined,label: 'Input Tracking',  page: 'distribution'),
      NavItem(icon: Icons.storefront_outlined,    label: 'Agro-Dealers',    page: 'dealers'),
      NavItem(icon: Icons.inventory_2_outlined,   label: 'Stock Levels',    page: 'stock'),
    ]),
    ('Compliance', [
      NavItem(icon: Icons.warning_amber_rounded,  label: 'Fraud Alerts',    page: 'fraud',  badge: 3),
      NavItem(icon: Icons.receipt_long_outlined,  label: 'Audit Log',       page: 'audit'),
      NavItem(icon: Icons.summarize_outlined,     label: 'Reports',         page: 'reports'),
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          Container(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppTheme.border))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(color: AppTheme.green600, borderRadius: BorderRadius.circular(9)),
                  child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
                ),
                const SizedBox(width: 10),
                const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('FarmTrack', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.text1)),
                  Text('Malawi · MoA', style: TextStyle(fontSize: 10, color: AppTheme.text3)),
                ]),
              ]),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(20)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  CircleAvatar(radius: 3, backgroundColor: AppTheme.green400),
                  SizedBox(width: 5),
                  Text('Season 2024/25 · Planting', style: TextStyle(fontSize: 10, color: AppTheme.green600, fontWeight: FontWeight.w500)),
                ]),
              ),
            ]),
          ),
          // Nav groups
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: _groups.map((g) => _NavGroup(
                  label: g.$1,
                  items: g.$2,
                  current: current,
                  onNav: onNav,
                )).toList(),
              ),
            ),
          ),
          // User row
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppTheme.border))),
            child: Row(children: [
              CircleAvatar(
                radius: 14, backgroundColor: AppTheme.green600,
                child: const Text('JM', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 9),
              const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('James Mwale', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.text1)),
                Text('National Admin · MoA', style: TextStyle(fontSize: 10, color: AppTheme.text3)),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}

class _NavGroup extends StatelessWidget {
  final String label;
  final List<NavItem> items;
  final String current;
  final ValueChanged<String> onNav;
  const _NavGroup({required this.label, required this.items, required this.current, required this.onNav});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
          child: Text(label.toUpperCase(),
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: .1, color: AppTheme.text3)),
        ),
        ...items.map((item) => _NavBtn(item: item, active: current == item.page, onTap: () => onNav(item.page))),
      ]),
    );
  }
}

class _NavBtn extends StatelessWidget {
  final NavItem item;
  final bool active;
  final VoidCallback onTap;
  const _NavBtn({required this.item, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: active ? AppTheme.green50 : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        child: Row(children: [
          Icon(item.icon, size: 15,
              color: active ? AppTheme.green600 : AppTheme.text2),
          const SizedBox(width: 9),
          Expanded(child: Text(item.label,
              style: TextStyle(fontSize: 12.5, fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                  color: active ? AppTheme.green600 : AppTheme.text2))),
          if (item.badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(color: AppTheme.coral50, borderRadius: BorderRadius.circular(10)),
              child: Text('${item.badge}',
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppTheme.coral600)),
            ),
        ]),
      ),
    );
  }
}
