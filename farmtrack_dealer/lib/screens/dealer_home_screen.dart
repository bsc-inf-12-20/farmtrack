import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/redemption.dart';
import '../services/api_service.dart';
import 'scan_screen.dart';
import 'history_screen.dart';
import 'dealer_profile_screen.dart';

class DealerHomeScreen extends StatefulWidget {
  const DealerHomeScreen({super.key});
  @override
  State<DealerHomeScreen> createState() => _DealerHomeScreenState();
}

class _DealerHomeScreenState extends State<DealerHomeScreen> {
  DealerProfile? _dealer;
  List<Redemption> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final dealerId = prefs.getString('dealer_id') ?? '';
      final results = await Future.wait([
        ApiService.getDealer(dealerId),
        ApiService.getHistory(dealerId),
      ]);
      final d = results[0]['dealer'] as Map<String, dynamic>;
      final histList = results[1]['history'] as List;

      final dealer = DealerProfile(
        id: d['id'] as String,
        name: d['name'] as String,
        district: d['district'] as String,
        location: d['location'] as String,
        phone: d['phone'] as String,
        quota: (d['quota'] as num).toInt(),
        used: (d['coupons_processed'] as num?)?.toInt() ?? 0,
      );

      final history = histList.map((r) => Redemption(
        couponCode: r['coupon_code'] as String,
        farmerName: r['farmer_name'] as String? ?? '—',
        farmerId:   r['farmer_id']   as String? ?? '—',
        inputType:  r['input_type']  as String? ?? '—',
        quantity:   r['quantity']    as String? ?? '—',
        timestamp:  _fmtTime(r['created_at'] as String?),
        success:    r['success'] as bool,
      )).toList();

      if (!mounted) return;
      setState(() { _dealer = dealer; _history = history; _loading = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _dealer = DealerProfile.mock();
        _history = Redemption.mockHistory();
        _loading = false;
      });
    }
  }

  String _fmtTime(String? iso) {
    if (iso == null) return '—';
    try {
      final dt = DateTime.parse(iso).toLocal();
      final now = DateTime.now();
      if (dt.day == now.day) return 'Today ${dt.hour.toString().padLeft(2,'0')}:${dt.minute.toString().padLeft(2,'0')}';
      return 'Yesterday';
    } catch (_) { return '—'; }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final dealer = _dealer!;
    final todayCount = _history.where((r) => r.timestamp.startsWith('Today') && r.success).length;

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Container(width: 30, height: 30,
              decoration: BoxDecoration(color: AppTheme.green600, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.eco_rounded, color: Colors.white, size: 16)),
          const SizedBox(width: 10),
          const Text('FarmTrack', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        ]),
        actions: [
          IconButton(
            icon: const CircleAvatar(radius: 14, backgroundColor: AppTheme.green50,
                child: Icon(Icons.store_outlined, size: 16, color: AppTheme.green600)),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DealerProfileScreen(dealer: dealer))),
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
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppTheme.green600, Color(0xFF27500A)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Agro-Dealer Portal', style: TextStyle(color: Colors.white70, fontSize: 11)),
                const SizedBox(height: 8),
                Text(dealer.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('${dealer.district} · ${dealer.location}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 12),
                Row(children: [
                  _StatPill(label: 'Quota', value: '${dealer.used}/${dealer.quota}'),
                  const SizedBox(width: 8),
                  _StatPill(label: 'Today', value: '$todayCount redeemed'),
                ]),
              ]),
            ),
            const SizedBox(height: 16),
            Card(child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Quota Utilisation', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  Text('${(dealer.utilisation * 100).round()}%',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.green600)),
                ]),
                const SizedBox(height: 10),
                ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(
                  value: dealer.utilisation, minHeight: 8,
                  backgroundColor: AppTheme.gray50,
                  valueColor: AlwaysStoppedAnimation(dealer.utilisation > .9 ? AppTheme.amber400 : AppTheme.green400),
                )),
                const SizedBox(height: 6),
                Text('${dealer.used} coupons processed of ${dealer.quota} allocated',
                    style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
              ]),
            )),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => const ScanScreen()));
                _load(); // refresh after scan
              },
              icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
              label: const Text('Scan Farmer Coupon', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppTheme.green600, foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            Row(children: [
              _StatCard(label: 'Today',     value: '$todayCount',                                          icon: Icons.today_outlined,            color: AppTheme.green600),
              const SizedBox(width: 10),
              _StatCard(label: 'This Week', value: '${_history.where((r) => r.success).length}',           icon: Icons.calendar_view_week_outlined, color: AppTheme.teal400),
              const SizedBox(width: 10),
              _StatCard(label: 'Rejected',  value: '${_history.where((r) => !r.success).length}',          icon: Icons.cancel_outlined,            color: AppTheme.coral400),
            ]),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Recent Redemptions', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                child: const Text('View all →', style: TextStyle(fontSize: 12, color: AppTheme.green600)),
              ),
            ]),
            const SizedBox(height: 8),
            ..._history.take(3).map((r) => _RedemptionTile(redemption: r)),
          ]),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label, value;
  const _StatPill({required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(20)),
    child: Text('$label: $value', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w500)),
  );
}

class _StatCard extends StatelessWidget {
  final String label, value; final IconData icon; final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Expanded(child: Card(
    child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
      Icon(icon, color: color, size: 22),
      const SizedBox(height: 6),
      Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
      const SizedBox(height: 2),
      Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
    ])),
  ));
}

class _RedemptionTile extends StatelessWidget {
  final Redemption redemption;
  const _RedemptionTile({required this.redemption});
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: Padding(padding: const EdgeInsets.all(12), child: Row(children: [
      Container(width: 38, height: 38,
          decoration: BoxDecoration(
            color: redemption.success ? AppTheme.green50 : AppTheme.coral50,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(redemption.success ? Icons.check_circle_outline : Icons.cancel_outlined,
              color: redemption.success ? AppTheme.green600 : AppTheme.coral400, size: 20)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(redemption.farmerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        Text('${redemption.inputType} · ${redemption.quantity}', style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(redemption.timestamp, style: const TextStyle(fontSize: 10, color: AppTheme.text3)),
        const SizedBox(height: 3),
        Text(redemption.couponCode, style: const TextStyle(fontSize: 10, color: AppTheme.text3, fontFamily: 'monospace')),
      ]),
    ])),
  );
}
