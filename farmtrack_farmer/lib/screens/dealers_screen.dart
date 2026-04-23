import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/farmer.dart';
import '../theme/app_theme.dart';

class DealersScreen extends StatelessWidget {
  const DealersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dealers = Dealer.mockList();
    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Agro-Dealers')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search dealers...',
                prefixIcon: Icon(Icons.search, size: 18),
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              itemCount: dealers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) => _DealerCard(dealer: dealers[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _DealerCard extends StatelessWidget {
  final Dealer dealer;
  const _DealerCard({required this.dealer});

  Future<void> _call(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone.replaceAll(' ', ''));
    if (await canLaunchUrl(uri)) launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 38, height: 38,
              decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.store_outlined, color: AppTheme.green600, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(dealer.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              Text(dealer.district, style: const TextStyle(fontSize: 11, color: AppTheme.text3)),
            ])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(20)),
              child: Text('${dealer.distanceKm} km',
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: AppTheme.green600)),
            ),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            const Icon(Icons.location_on_outlined, size: 13, color: AppTheme.text3),
            const SizedBox(width: 4),
            Text(dealer.location, style: const TextStyle(fontSize: 11, color: AppTheme.text2)),
          ]),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _call(dealer.phone),
                icon: const Icon(Icons.phone_outlined, size: 14),
                label: Text(dealer.phone, style: const TextStyle(fontSize: 11)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.green600,
                  side: const BorderSide(color: AppTheme.border),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
