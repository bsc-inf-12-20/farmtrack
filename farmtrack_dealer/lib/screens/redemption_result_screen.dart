import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';

class RedemptionResultScreen extends StatefulWidget {
  final String couponCode;
  const RedemptionResultScreen({super.key, required this.couponCode});
  @override
  State<RedemptionResultScreen> createState() => _RedemptionResultScreenState();
}

class _RedemptionResultScreenState extends State<RedemptionResultScreen> {
  bool _loading = true;
  bool _valid = false;
  Map<String, String> _data = {};

  @override
  void initState() {
    super.initState();
    _verify();
  }

  Future<void> _verify() async {
    try {
      final data = await ApiService.verifyCoupon(widget.couponCode);
      if (!mounted) return;
      final coupon = data['coupon'] as Map<String, dynamic>;
      setState(() {
        _loading = false;
        _valid = true;
        _data = {
          'farmer': coupon['farmer_name'] as String? ?? '',
          'id':     coupon['farmer_id']   as String? ?? '',
          'input':  coupon['input_type']  as String? ?? '',
          'qty':    coupon['quantity']    as String? ?? '',
          'district': coupon['farmer_district'] as String? ?? '',
        };
      });
    } on ApiException {
      if (!mounted) return;
      setState(() { _loading = false; _valid = false; });
    } catch (_) {
      if (!mounted) return;
      setState(() { _loading = false; _valid = false; });
    }
  }

  Future<void> _confirmRedemption() async {
    setState(() => _loading = true);
    try {
      await ApiService.redeemCoupon(widget.couponCode);
      if (!mounted) return;
      Navigator.popUntil(context, (r) => r.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Coupon ${widget.couponCode} redeemed successfully'),
        backgroundColor: AppTheme.green600,
      ));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.message),
        backgroundColor: AppTheme.coral400,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Coupon Verification')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _loading
            ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Verifying coupon...', style: TextStyle(color: AppTheme.text2)),
              ]))
            : _valid ? _ValidResult(code: widget.couponCode, data: _data, onConfirm: _confirmRedemption)
                     : _InvalidResult(code: widget.couponCode, onRetry: () => Navigator.pop(context)),
      ),
    );
  }
}

class _ValidResult extends StatelessWidget {
  final String code;
  final Map<String, String> data;
  final VoidCallback onConfirm;
  const _ValidResult({required this.code, required this.data, required this.onConfirm});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppTheme.green400.withValues(alpha: .4))),
        child: Row(children: [
          const Icon(Icons.verified_rounded, color: AppTheme.green600, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Valid Coupon', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppTheme.green600)),
            Text(code, style: const TextStyle(fontSize: 12, color: AppTheme.green600, fontFamily: 'monospace')),
          ])),
        ]),
      ),
      const SizedBox(height: 20),
      const Text('Farmer Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Card(child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(children: [
          _Row(Icons.person_outline,      'Farmer',    data['farmer'] ?? ''),
          _Row(Icons.badge_outlined,      'Farmer ID', data['id'] ?? ''),
          _Row(Icons.location_on_outlined,'District',  data['district'] ?? ''),
        ]),
      )),
      const SizedBox(height: 16),
      const Text('Input to Dispense', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
      const SizedBox(height: 12),
      Card(child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(width: 48, height: 48,
              decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.grass_outlined, color: AppTheme.green600, size: 24)),
          const SizedBox(width: 14),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(data['input'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            Text(data['qty'] ?? '', style: const TextStyle(fontSize: 13, color: AppTheme.text2)),
          ]),
        ]),
      )),
      const SizedBox(height: 24),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppTheme.amber50, borderRadius: BorderRadius.circular(8)),
        child: const Row(children: [
          Icon(Icons.info_outline, color: AppTheme.amber400, size: 16),
          SizedBox(width: 8),
          Expanded(child: Text('Confirm only after physically dispensing the input to the farmer.',
              style: TextStyle(fontSize: 12, color: AppTheme.amber400))),
        ]),
      ),
      const Spacer(),
      ElevatedButton.icon(
        onPressed: onConfirm,
        icon: const Icon(Icons.check_rounded),
        label: const Text('Confirm Redemption'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: AppTheme.green600, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ]);
  }
}

class _InvalidResult extends StatelessWidget {
  final String code;
  final VoidCallback onRetry;
  const _InvalidResult({required this.code, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
        width: 72, height: 72,
        decoration: const BoxDecoration(color: AppTheme.coral50, shape: BoxShape.circle),
        child: const Icon(Icons.cancel_outlined, color: AppTheme.coral400, size: 36),
      ),
      const SizedBox(height: 16),
      const Text('Invalid Coupon', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text(code, style: const TextStyle(fontSize: 13, color: AppTheme.text2, fontFamily: 'monospace')),
      const SizedBox(height: 12),
      const Text('This coupon is invalid, already redeemed, or blocked.\nDo not dispense any inputs.',
          textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: AppTheme.text2)),
      const SizedBox(height: 32),
      ElevatedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Scan Again'),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: AppTheme.coral400, foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    ]);
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _Row(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    child: Row(children: [
      Icon(icon, size: 15, color: AppTheme.text3),
      const SizedBox(width: 10),
      Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
      const Spacer(),
      Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ]),
  );
}
