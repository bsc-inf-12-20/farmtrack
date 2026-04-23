import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/farmer.dart';
import '../theme/app_theme.dart';

class CouponsScreen extends StatelessWidget {
  final Farmer farmer;
  const CouponsScreen({super.key, required this.farmer});

  @override
  Widget build(BuildContext context) {
    final coupons = Coupon.mockList();
    return Scaffold(
      appBar: AppBar(title: const Text('My Coupons')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: coupons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => _CouponCard(coupon: coupons[i]),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  final Coupon coupon;
  const _CouponCard({required this.coupon});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: coupon.redeemed ? null : () => _showQR(context),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            // QR preview or redeemed icon
            Container(
              width: 52, height: 52,
              decoration: BoxDecoration(
                color: coupon.redeemed ? AppTheme.bg : AppTheme.green50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: coupon.redeemed
                  ? const Icon(Icons.check_circle_outline, color: AppTheme.text3, size: 26)
                  : const Icon(Icons.qr_code_2_rounded, color: AppTheme.green600, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(coupon.inputType, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 2),
                Text(coupon.quantity, style: const TextStyle(fontSize: 12, color: AppTheme.text2)),
                const SizedBox(height: 4),
                Text(coupon.dealer, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
              ],
            )),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              _StatusBadge(redeemed: coupon.redeemed),
              const SizedBox(height: 6),
              Text(coupon.code, style: const TextStyle(fontSize: 10, color: AppTheme.text3, fontFamily: 'monospace')),
              if (!coupon.redeemed) ...[
                const SizedBox(height: 6),
                const Text('Tap to show QR', style: TextStyle(fontSize: 10, color: AppTheme.green600)),
              ],
            ]),
          ]),
        ),
      ),
    );
  }

  void _showQR(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 40, height: 4, decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 20),
          Text(coupon.inputType, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(coupon.quantity, style: const TextStyle(fontSize: 13, color: AppTheme.text2)),
          const SizedBox(height: 24),
          QrImageView(data: coupon.code, version: QrVersions.auto, size: 200),
          const SizedBox(height: 16),
          Text(coupon.code, style: const TextStyle(fontSize: 13, fontFamily: 'monospace', color: AppTheme.text2)),
          const SizedBox(height: 8),
          Text('Show this QR code to: ${coupon.dealer}',
              style: const TextStyle(fontSize: 12, color: AppTheme.text3), textAlign: TextAlign.center),
          Text(coupon.dealerLocation, style: const TextStyle(fontSize: 12, color: AppTheme.text3)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.amber50, borderRadius: BorderRadius.circular(8)),
            child: const Row(children: [
              Icon(Icons.info_outline, color: AppTheme.amber400, size: 16),
              SizedBox(width: 8),
              Expanded(child: Text('This coupon can only be redeemed once. Do not share your QR code.',
                  style: TextStyle(fontSize: 11, color: AppTheme.amber400))),
            ]),
          ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool redeemed;
  const _StatusBadge({required this.redeemed});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: redeemed ? AppTheme.bg : AppTheme.green50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        redeemed ? 'Redeemed' : 'Available',
        style: TextStyle(
          fontSize: 10, fontWeight: FontWeight.w600,
          color: redeemed ? AppTheme.text3 : AppTheme.green600,
        ),
      ),
    );
  }
}
