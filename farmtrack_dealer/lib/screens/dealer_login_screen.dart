import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../services/api_service.dart';
import 'dealer_home_screen.dart';

class DealerLoginScreen extends StatefulWidget {
  const DealerLoginScreen({super.key});
  @override
  State<DealerLoginScreen> createState() => _DealerLoginScreenState();
}

class _DealerLoginScreenState extends State<DealerLoginScreen> {
  final _idCtrl    = TextEditingController();
  final _pinCtrl   = TextEditingController();
  bool _loading    = false;
  bool _obscurePin = true;
  String? _error;

  Future<void> _login() async {
    final id  = _idCtrl.text.trim();
    final pin = _pinCtrl.text.trim();
    if (id.isEmpty || pin.isEmpty) {
      setState(() => _error = 'Please enter your Dealer ID and PIN.');
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ApiService.login(id, pin);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DealerHomeScreen()));
    } on ApiException catch (e) {
      setState(() { _loading = false; _error = e.message; });
    } catch (_) {
      setState(() { _loading = false; _error = 'Connection failed. Check your network.'; });
    }
  }

  @override
  void dispose() { _idCtrl.dispose(); _pinCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(children: [
            // Hero
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 48, 24, 36),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1D9E75), Color(0xFF0F6E56)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.storefront_outlined, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('FarmTrack Malawi', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                    Text('Agro-Dealer Portal', style: TextStyle(color: Colors.white70, fontSize: 11)),
                  ]),
                ]),
                const SizedBox(height: 32),
                const Icon(Icons.qr_code_scanner_rounded, color: Colors.white54, size: 64),
                const SizedBox(height: 16),
                const Text('Dealer Sign In', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -.5)),
                const SizedBox(height: 6),
                const Text('Scan farmer coupons and record\ninput redemptions securely.',
                    style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Sign in to your account', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                const Text('Use your Dealer ID and PIN issued by MoA.',
                    style: TextStyle(fontSize: 13, color: AppTheme.text2)),
                const SizedBox(height: 24),
                TextField(
                  controller: _idCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Dealer ID', hintText: 'e.g. MZ-0041',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _pinCtrl,
                  obscureText: _obscurePin,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: 'PIN', hintText: '6-digit PIN',
                    prefixIcon: const Icon(Icons.lock_outline),
                    counterText: '',
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePin ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 18),
                      onPressed: () => setState(() => _obscurePin = !_obscurePin),
                    ),
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppTheme.coral50, borderRadius: BorderRadius.circular(10)),
                    child: Row(children: [
                      const Icon(Icons.error_outline, color: AppTheme.coral400, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(_error!, style: const TextStyle(fontSize: 12, color: AppTheme.coral400))),
                    ]),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _loading ? null : _login,
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1D9E75)),
                  icon: _loading
                      ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.login_rounded, size: 18),
                  label: const Text('Sign In'),
                ),
                const SizedBox(height: 24),
                const Center(child: Text('Need help? Call 0800 123 456 (toll-free)',
                    style: TextStyle(fontSize: 12, color: AppTheme.text3))),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
