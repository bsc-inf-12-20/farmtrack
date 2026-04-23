import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../services/local_db.dart';
import '../services/api_service.dart';
import '../models/farmer.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneCtrl = TextEditingController();
  final _otpCtrl   = TextEditingController();
  bool _loading    = false;
  bool _otpSent    = false;
  String? _error;
  int _resendSeconds = 0;

  Future<void> _sendOtp() async {
    final phone = _phoneCtrl.text.trim();
    if (!_isValidMalawiPhone(phone)) {
      setState(() => _error = AppLocalizations.of(context)!.invalidPhone);
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await ApiService.requestOtp(phone);
      setState(() { _loading = false; _otpSent = true; _resendSeconds = 30; });
      _startResendTimer();
    } on ApiException catch (e) {
      setState(() { _loading = false; _error = e.message; });
    } catch (_) {
      setState(() { _loading = false; _error = 'Connection failed. Check your network.'; });
    }
  }

  void _startResendTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      setState(() => _resendSeconds = (_resendSeconds - 1).clamp(0, 30));
      return _resendSeconds > 0;
    });
  }

  Future<void> _verifyOtp() async {
    setState(() { _loading = true; _error = null; });
    try {
      final phone = _phoneCtrl.text.trim();
      final data = await ApiService.verifyOtp(phone, _otpCtrl.text.trim());
      if (!mounted) return;
      if (data['registered'] == true && data['farmer'] != null) {
        final f = data['farmer'] as Map<String, dynamic>;
        final farmer = Farmer(
          id: f['id'], name: f['name'], district: f['district'],
          village: f['village'], phone: f['phone'], status: f['status'],
          farmSizeHa: (f['farm_size_ha'] as num).toDouble(),
          season: f['season'] ?? '2024/25',
        );
        await LocalDb.saveFarmer(farmer);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('farmer_id', farmer.id);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else {
        // Unregistered — still go to home, will show limited view
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } on ApiException catch (e) {
      setState(() { _loading = false; _error = e.statusCode == 401 ? AppLocalizations.of(context)!.invalidOtp : e.message; });
    } catch (_) {
      setState(() { _loading = false; _error = 'Connection failed. Check your network.'; });
    }
  }

  bool _isValidMalawiPhone(String phone) {
    final clean = phone.replaceAll(RegExp(r'[\s\-]'), '');
    return RegExp(r'^(\+265|0)[0-9]{9}$').hasMatch(clean);
  }

  @override
  void dispose() { _phoneCtrl.dispose(); _otpCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Hero banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 48, 24, 36),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppTheme.green600, Color(0xFF27500A)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.eco_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('FarmTrack Malawi', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                      Text('Ministry of Agriculture', style: TextStyle(color: Colors.white70, fontSize: 11)),
                    ]),
                  ]),
                  const SizedBox(height: 32),
                  const Icon(Icons.agriculture_rounded, color: Colors.white54, size: 64),
                  const SizedBox(height: 16),
                  const Text('Farmer Portal', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w700, letterSpacing: -.5)),
                  const SizedBox(height: 6),
                  const Text('Access your subsidies, coupons\nand agro-dealer information.',
                      style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.5)),
                ]),
              ),
              // Form
              Padding(
                padding: const EdgeInsets.all(24),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _otpSent
                      ? _OtpStep(key: const ValueKey('otp'), phone: _phoneCtrl.text.trim(),
                          ctrl: _otpCtrl, loading: _loading, error: _error,
                          resendSeconds: _resendSeconds, onVerify: _verifyOtp,
                          onResend: _resendSeconds == 0 ? _sendOtp : null,
                          onBack: () => setState(() { _otpSent = false; _error = null; }), l: l)
                      : _PhoneStep(key: const ValueKey('phone'), ctrl: _phoneCtrl,
                          loading: _loading, error: _error, onSend: _sendOtp, l: l),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text(l.helpLine, style: const TextStyle(fontSize: 12, color: AppTheme.text3)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhoneStep extends StatelessWidget {
  final TextEditingController ctrl;
  final bool loading;
  final String? error;
  final VoidCallback onSend;
  final AppLocalizations l;
  const _PhoneStep({super.key, required this.ctrl, required this.loading, required this.error, required this.onSend, required this.l});

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(l.phoneNumber, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
    const SizedBox(height: 6),
    Text(l.sendCode, style: const TextStyle(fontSize: 13, color: AppTheme.text2)),
    const SizedBox(height: 24),
    TextField(
      controller: ctrl,
      keyboardType: TextInputType.phone,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s]'))],
      decoration: InputDecoration(labelText: l.phoneNumber, hintText: l.phoneHint,
          prefixIcon: const Icon(Icons.phone_outlined)),
    ),
    if (error != null) _ErrorBox(error: error!),
    const SizedBox(height: 20),
    ElevatedButton.icon(
      onPressed: loading ? null : onSend,
      icon: loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
          : const Icon(Icons.send_rounded, size: 18),
      label: Text(l.sendCode),
    ),
  ]);
}

class _OtpStep extends StatelessWidget {
  final String phone;
  final TextEditingController ctrl;
  final bool loading;
  final String? error;
  final int resendSeconds;
  final VoidCallback onVerify;
  final VoidCallback? onResend;
  final VoidCallback onBack;
  final AppLocalizations l;
  const _OtpStep({super.key, required this.phone, required this.ctrl, required this.loading,
      required this.error, required this.resendSeconds, required this.onVerify,
      required this.onResend, required this.onBack, required this.l});

  @override
  Widget build(BuildContext context) {
    final pinTheme = PinTheme(
      width: 52, height: 56,
      textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.text1),
      decoration: BoxDecoration(
        border: Border.all(color: AppTheme.border, width: 1.5),
        borderRadius: BorderRadius.circular(12),
        color: AppTheme.surface,
      ),
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      GestureDetector(
        onTap: onBack,
        child: Row(children: [
          const Icon(Icons.arrow_back_ios_new_rounded, size: 14, color: AppTheme.text2),
          const SizedBox(width: 6),
          Text(l.enterOtp, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        ]),
      ),
      const SizedBox(height: 8),
      Text(l.otpSentTo(phone), style: const TextStyle(fontSize: 13, color: AppTheme.text2)),
      Container(
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: AppTheme.green50, borderRadius: BorderRadius.circular(8)),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.info_outline, size: 13, color: AppTheme.green600),
          SizedBox(width: 6),
          Text('Demo code: 123456', style: TextStyle(fontSize: 11, color: AppTheme.green600, fontWeight: FontWeight.w500)),
        ]),
      ),
      const SizedBox(height: 28),
      Center(child: Pinput(
        controller: ctrl, length: 6,
        defaultPinTheme: pinTheme,
        focusedPinTheme: pinTheme.copyWith(
          decoration: pinTheme.decoration!.copyWith(border: Border.all(color: AppTheme.green400, width: 2)),
        ),
        onCompleted: (_) => onVerify(),
      )),
      if (error != null) _ErrorBox(error: error!),
      const SizedBox(height: 24),
      ElevatedButton.icon(
        onPressed: loading ? null : onVerify,
        icon: loading ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : const Icon(Icons.verified_rounded, size: 18),
        label: Text(l.verify),
      ),
      const SizedBox(height: 14),
      Center(child: TextButton(
        onPressed: onResend,
        child: Text(
          resendSeconds > 0 ? '${l.resendCode} (${resendSeconds}s)' : l.resendCode,
          style: TextStyle(fontSize: 13, color: resendSeconds > 0 ? AppTheme.text3 : AppTheme.green600),
        ),
      )),
    ]);
  }
}

class _ErrorBox extends StatelessWidget {
  final String error;
  const _ErrorBox({required this.error});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppTheme.coral50, borderRadius: BorderRadius.circular(10)),
    child: Row(children: [
      const Icon(Icons.error_outline, color: AppTheme.coral400, size: 16),
      const SizedBox(width: 8),
      Expanded(child: Text(error, style: const TextStyle(fontSize: 12, color: AppTheme.coral400))),
    ]),
  );
}
