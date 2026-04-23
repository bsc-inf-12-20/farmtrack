import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/farmer.dart';
import '../services/local_db.dart';
import '../l10n/app_localizations.dart';
import '../widgets/offline_banner.dart';
import 'profile_screen.dart';
import 'coupons_screen.dart';
import 'dealers_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Farmer? _farmer;
  List<Coupon> _coupons = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final farmer = await LocalDb.getFarmer('FT-204812') ?? Farmer.mock();
    final coupons = await LocalDb.getCoupons();
    if (!mounted) return;
    setState(() { _farmer = farmer; _coupons = coupons.isNotEmpty ? coupons : Coupon.mockList(); });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final farmer = _farmer;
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
          if (farmer != null)
            IconButton(
              icon: const CircleAvatar(
                radius: 14, backgroundColor: AppTheme.green50,
                child: Icon(Icons.person_outline, size: 16, color: AppTheme.green600),
              ),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(farmer: farmer))),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(
            child: farmer == null
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _load,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        _WelcomeCard(farmer: farmer, l: l),
                        const SizedBox(height: 16),
                        _StatusCard(farmer: farmer, l: l),
                        const SizedBox(height: 16),
                        Text(l.quickActions, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 10),
                        _QuickActions(farmer: farmer, coupons: _coupons, l: l),
                        const SizedBox(height: 16),
                        _CouponSummary(farmer: farmer, coupons: _coupons, l: l),
                      ]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeCard extends StatelessWidget {
  final Farmer farmer;
  final AppLocalizations l;
  const _WelcomeCard({required this.farmer, required this.l});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.green600, Color(0xFF27500A)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.wb_sunny_outlined, color: Colors.white70, size: 14),
          const SizedBox(width: 5),
          Text(l.season(farmer.season), style: const TextStyle(color: Colors.white70, fontSize: 11)),
        ]),
        const SizedBox(height: 10),
        Text(l.hello(farmer.name.split(' ').first),
            style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text('${farmer.district} · ${farmer.village}',
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(20)),
          child: Text(farmer.id,
              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: .5)),
        ),
      ]),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final Farmer farmer;
  final AppLocalizations l;
  const _StatusCard({required this.farmer, required this.l});

  @override
  Widget build(BuildContext context) {
    final isVerified = farmer.status == 'verified';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: isVerified ? AppTheme.green50 : AppTheme.amber50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(isVerified ? Icons.verified_outlined : Icons.pending_outlined,
                color: isVerified ? AppTheme.green600 : AppTheme.amber400, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(isVerified ? l.registrationVerified : l.registrationPending,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            Text(l.farmDetails(farmer.farmSizeHa.toString()),
                style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isVerified ? AppTheme.green50 : AppTheme.amber50,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(isVerified ? l.active : l.pending,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                    color: isVerified ? AppTheme.green600 : AppTheme.amber400)),
          ),
        ]),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  final Farmer farmer;
  final List<Coupon> coupons;
  final AppLocalizations l;
  const _QuickActions({required this.farmer, required this.coupons, required this.l});

  @override
  Widget build(BuildContext context) {
    final actions = [
      _Action(icon: Icons.qr_code_2_rounded, label: l.myCoupons, color: AppTheme.green600,
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CouponsScreen(farmer: farmer, coupons: coupons)))),
      _Action(icon: Icons.store_outlined, label: l.findDealer, color: const Color(0xFF1D9E75),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DealersScreen()))),
      _Action(icon: Icons.person_outline, label: l.myProfile, color: const Color(0xFF378ADD),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProfileScreen(farmer: farmer)))),
      _Action(icon: Icons.help_outline_rounded, label: l.help, color: AppTheme.text2,
          onTap: () => _showHelp(context)),
    ];
    return GridView.count(
      crossAxisCount: 4, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8, crossAxisSpacing: 8,
      children: actions.map((a) => _ActionTile(action: a)).toList(),
    );
  }

  void _showHelp(BuildContext context) {
    showModalBottomSheet(context: context, builder: (_) => Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.helpSupport, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        const Text('0800 123 456', style: TextStyle(fontSize: 13)),
        const SizedBox(height: 6),
        Text(l.helpAvailability, style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
        const SizedBox(height: 20),
      ]),
    ));
  }
}

class _Action {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _Action({required this.icon, required this.label, required this.color, required this.onTap});
}

class _ActionTile extends StatelessWidget {
  final _Action action;
  const _ActionTile({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: action.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface, borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(action.icon, color: action.color, size: 26),
          const SizedBox(height: 6),
          Text(action.label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}

class _CouponSummary extends StatelessWidget {
  final Farmer farmer;
  final List<Coupon> coupons;
  final AppLocalizations l;
  const _CouponSummary({required this.farmer, required this.coupons, required this.l});

  @override
  Widget build(BuildContext context) {
    final pending = coupons.where((c) => !c.redeemed).length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(l.inputCoupons, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                  builder: (_) => CouponsScreen(farmer: farmer, coupons: coupons))),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              child: Text(l.viewAll, style: const TextStyle(fontSize: 12, color: AppTheme.green600)),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            _CouponStat(label: l.total, value: '${coupons.length}', color: AppTheme.green600),
            const SizedBox(width: 10),
            _CouponStat(label: l.pending, value: '$pending', color: AppTheme.amber400),
            const SizedBox(width: 10),
            _CouponStat(label: l.redeemed, value: '${coupons.length - pending}', color: AppTheme.text2),
          ]),
        ]),
      ),
    );
  }
}

class _CouponStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _CouponStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: AppTheme.bg, borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
      ]),
    ));
  }
}
