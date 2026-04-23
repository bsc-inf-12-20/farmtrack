import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/district_data.dart';
import '../services/api_service.dart';
import 'village_screen.dart';
import 'district_farmers_screen.dart';
import 'district_alerts_screen.dart';
import 'district_profile_screen.dart';

class DistrictHomeScreen extends StatefulWidget {
  const DistrictHomeScreen({super.key});
  @override
  State<DistrictHomeScreen> createState() => _DistrictHomeScreenState();
}

class _DistrictHomeScreenState extends State<DistrictHomeScreen> {
  DistrictOfficer? _officer;
  List<VillageProgress> _villages = [];
  List<DistrictAlert> _alerts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('officer_email') ?? '';
      // Derive district from stored user data or API
      final meData = await ApiService.getMe();
      final user = meData['user'] as Map<String, dynamic>;
      final district = user['district'] as String? ?? 'Zomba';
      final name = user['name'] as String? ?? email;

      final distData = await ApiService.getMyDistrict(district);
      final villageData = await ApiService.getVillages(district);
      final alertData = await ApiService.getAlerts();

      if (!mounted) return;

      final villages = (villageData['villages'] as List).map((v) {
        final reg = (v['registered'] as num?)?.toInt() ?? 0;
        final issued = (v['coupons_issued'] as num?)?.toInt() ?? 1;
        final redeemed = (v['coupons_redeemed'] as num?)?.toInt() ?? 0;
        // Use a target of 120% of registered as a proxy
        final target = (reg * 1.2).round().clamp(reg, reg + 100);
        return VillageProgress(
          name: v['name'] as String,
          ta: v['ta'] as String? ?? '',
          registered: reg,
          target: target,
          distributed: issued > 0 ? redeemed / issued : 0.0,
        );
      }).toList();

      final alerts = (alertData['alerts'] as List).map((a) => DistrictAlert(
        title: a['title'] as String,
        description: a['description'] as String,
        priority: a['priority'] as String,
        village: a['district'] as String? ?? '',
      )).toList();

      setState(() {
        _officer = DistrictOfficer(name: name, district: district, role: 'District Agriculture Officer');
        _villages = villages;
        _alerts = alerts;
        _loading = false;
      });
    } catch (_) {
      // Fallback to mock on error
      if (!mounted) return;
      setState(() {
        _officer = DistrictOfficer.mock();
        _villages = VillageProgress.mock();
        _alerts = DistrictAlert.mock();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final officer = _officer!;
    final totalReg    = _villages.fold(0, (a, b) => a + b.registered);
    final totalTarget = _villages.fold(0, (a, b) => a + b.target);

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(
            width: 30, height: 30,
            decoration: BoxDecoration(color: AppTheme.green600, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 16),
          ),
          const SizedBox(width: 10),
          const Text('FarmTrack', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ]),
        actions: [
          IconButton(
            icon: const CircleAvatar(
              radius: 14, backgroundColor: AppTheme.green50,
              child: Icon(Icons.person_outline, size: 16, color: AppTheme.green600),
            ),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => DistrictProfileScreen(officer: officer))),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _DistrictBanner(officer: officer, totalReg: totalReg, totalTarget: totalTarget),
            const SizedBox(height: 16),
            if (_alerts.isNotEmpty) _AlertsStrip(alerts: _alerts, onTap: () =>
                Navigator.push(context, MaterialPageRoute(builder: (_) => DistrictAlertsScreen(alerts: _alerts, onResolve: _load)))),
            if (_alerts.isNotEmpty) const SizedBox(height: 16),
            const Text('Quick Actions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            _QuickActions(officer: officer, villages: _villages, alerts: _alerts, onRefresh: _load),
            const SizedBox(height: 16),
            Row(children: [
              _StatCard(label: 'Registered', value: '$totalReg',          color: AppTheme.green600, icon: Icons.people_outline),
              const SizedBox(width: 10),
              _StatCard(label: 'Target',     value: '$totalTarget',        color: AppTheme.teal400,  icon: Icons.flag_outlined),
              const SizedBox(width: 10),
              _StatCard(label: 'Villages',   value: '${_villages.length}', color: AppTheme.blue400,  icon: Icons.location_on_outlined),
            ]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Village Progress', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VillageScreen(villages: _villages))),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                child: const Text('View all →', style: TextStyle(fontSize: 12, color: AppTheme.green600)),
              ),
            ]),
            const SizedBox(height: 8),
            ..._villages.take(4).map((v) => _VillageTile(village: v)),
          ]),
        ),
      ),
    );
  }
}

class _DistrictBanner extends StatelessWidget {
  final DistrictOfficer officer;
  final int totalReg, totalTarget;
  const _DistrictBanner({required this.officer, required this.totalReg, required this.totalTarget});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [AppTheme.green600, Color(0xFF27500A)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(officer.role, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      const SizedBox(height: 8),
      Text(officer.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 2),
      Text('${officer.district} District', style: const TextStyle(color: Colors.white70, fontSize: 12)),
      const SizedBox(height: 14),
      Row(children: [
        _BannerStat(label: 'Registered', value: '$totalReg'),
        const SizedBox(width: 10),
        _BannerStat(label: 'Target', value: '$totalTarget'),
        const SizedBox(width: 10),
        _BannerStat(label: 'Progress',
            value: totalTarget > 0 ? '${(totalReg / totalTarget * 100).round()}%' : '—'),
      ]),
    ]),
  );
}

class _BannerStat extends StatelessWidget {
  final String label, value;
  const _BannerStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(8)),
    child: Column(children: [
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700)),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
    ]),
  );
}

class _AlertsStrip extends StatelessWidget {
  final List<DistrictAlert> alerts;
  final VoidCallback onTap;
  const _AlertsStrip({required this.alerts, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final high = alerts.where((a) => a.priority == 'high').length;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.coral50, borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.coral400.withValues(alpha: .3)),
        ),
        child: Row(children: [
          const Icon(Icons.warning_amber_rounded, color: AppTheme.coral400, size: 18),
          const SizedBox(width: 10),
          Expanded(child: Text('${alerts.length} active alerts · $high high priority',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppTheme.coral600))),
          const Icon(Icons.chevron_right, color: AppTheme.coral400, size: 18),
        ]),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final DistrictOfficer officer;
  final List<VillageProgress> villages;
  final List<DistrictAlert> alerts;
  final VoidCallback onRefresh;
  const _QuickActions({required this.officer, required this.villages, required this.alerts, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final items = [
      _QA(icon: Icons.people_outline,        label: 'Farmers',  color: AppTheme.green600,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DistrictFarmersScreen()))),
      _QA(icon: Icons.location_on_outlined,  label: 'Villages', color: AppTheme.teal400,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => VillageScreen(villages: villages)))),
      _QA(icon: Icons.warning_amber_rounded, label: 'Alerts',   color: AppTheme.coral400,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DistrictAlertsScreen(alerts: alerts, onResolve: onRefresh)))),
      _QA(icon: Icons.person_outline,        label: 'Profile',  color: AppTheme.blue400,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DistrictProfileScreen(officer: officer)))),
    ];
    return GridView.count(
      crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8, crossAxisSpacing: 8,
      children: items.map((a) => GestureDetector(
        onTap: a.onTap,
        child: Container(
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.border)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(a.icon, color: a.color, size: 26),
            const SizedBox(height: 6),
            Text(a.label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
          ]),
        ),
      )).toList(),
    );
  }
}

class _QA {
  final IconData icon; final String label; final Color color; final VoidCallback onTap;
  const _QA({required this.icon, required this.label, required this.color, required this.onTap});
}

class _StatCard extends StatelessWidget {
  final String label, value; final Color color; final IconData icon;
  const _StatCard({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) => Expanded(child: Card(
    child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
    ])),
  ));
}

class _VillageTile extends StatelessWidget {
  final VillageProgress village;
  const _VillageTile({required this.village});

  @override
  Widget build(BuildContext context) {
    final color = village.regPct >= .8 ? AppTheme.green400
        : village.regPct >= .6 ? AppTheme.amber400 : AppTheme.coral400;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(village.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(village.ta, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
          ])),
          Text('${village.registered}/${village.target}', style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
          const SizedBox(width: 8),
          Text('${(village.regPct * 100).round()}%',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ]),
        const SizedBox(height: 8),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
          value: village.regPct, minHeight: 5,
          backgroundColor: AppTheme.gray50,
          valueColor: AlwaysStoppedAnimation(color),
        )),
      ])),
    );
  }
}
