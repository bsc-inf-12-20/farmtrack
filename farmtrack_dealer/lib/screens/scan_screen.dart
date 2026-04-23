import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../theme/app_theme.dart';
import 'redemption_result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  bool _scanned = false;
  final _controller = MobileScannerController();

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;
    final code = capture.barcodes.firstOrNull?.rawValue;
    if (code == null) return;
    _scanned = true;
    _controller.stop();
    Navigator.pushReplacement(context, MaterialPageRoute(
      builder: (_) => RedemptionResultScreen(couponCode: code),
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Coupon QR'),
        actions: [
          IconButton(icon: const Icon(Icons.flash_on_outlined), onPressed: () => _controller.toggleTorch()),
          IconButton(icon: const Icon(Icons.flip_camera_ios_outlined), onPressed: () => _controller.switchCamera()),
        ],
      ),
      body: Stack(children: [
        MobileScanner(controller: _controller, onDetect: _onDetect),
        // Overlay
        Center(child: Container(
          width: 240, height: 240,
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.green400, width: 2.5),
            borderRadius: BorderRadius.circular(16),
          ),
        )),
        Positioned(bottom: 40, left: 0, right: 0,
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
              child: const Text('Point camera at farmer\'s QR code',
                  style: TextStyle(color: Colors.white, fontSize: 13)),
            ),
            const SizedBox(height: 16),
            // Manual entry fallback
            TextButton(
              onPressed: () => _showManualEntry(context),
              child: const Text('Enter code manually', style: TextStyle(color: AppTheme.green400, fontSize: 13)),
            ),
          ]),
        ),
      ]),
    );
  }

  void _showManualEntry(BuildContext context) {
    final ctrl = TextEditingController();
    showModalBottomSheet(context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(24, 20, 24, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Enter Coupon Code', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 14),
          TextField(
            controller: ctrl,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'e.g. FT-C9812',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                Navigator.pop(context);
                Navigator.pushReplacement(context, MaterialPageRoute(
                  builder: (_) => RedemptionResultScreen(couponCode: ctrl.text.trim()),
                ));
              }
            },
            child: const Text('Verify Coupon'),
          ),
        ]),
      ),
    );
  }
}
