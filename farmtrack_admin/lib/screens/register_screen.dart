import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/shared.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _district;
  bool _saved = false;

  final _districts = ['Lilongwe','Blantyre','Zomba','Mzuzu','Kasungu','Salima','Dedza','Mangochi','Chiradzulu','Mulanje'];

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      const TopBar(title: 'Register Farmer', breadcrumb: 'Farmers · Register'),
      Expanded(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 3, child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: _saved ? _SuccessBanner(onReset: () => setState(() => _saved = false))
                  : Form(
                key: _formKey,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Personal Information', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: _field('First Name', required: true)),
                    const SizedBox(width: 14),
                    Expanded(child: _field('Last Name', required: true)),
                  ]),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: _field('National ID (NID)')),
                    const SizedBox(width: 14),
                    Expanded(child: _field('Phone Number', hint: '+265 999 000 000')),
                  ]),
                  const SizedBox(height: 20),
                  const Text('Location', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: _dropdownField()),
                    const SizedBox(width: 14),
                    Expanded(child: _field('Village / TA')),
                  ]),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: _field('GPS Latitude', hint: '-13.9626')),
                    const SizedBox(width: 14),
                    Expanded(child: _field('GPS Longitude', hint: '33.7741')),
                  ]),
                  const SizedBox(height: 20),
                  const Text('Farm Details', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(child: _field('Farm Size (hectares)', hint: '1.5')),
                    const SizedBox(width: 14),
                    Expanded(child: _field('Primary Crop', hint: 'Maize')),
                  ]),
                  const SizedBox(height: 20),
                  const Divider(color: AppTheme.border),
                  const SizedBox(height: 14),
                  Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                    OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.border)),
                      child: const Text('Clear', style: TextStyle(color: AppTheme.text2)),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) setState(() => _saved = true);
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppTheme.green600, foregroundColor: Colors.white),
                      child: const Text('Register Farmer'),
                    ),
                  ]),
                ]),
              ),
            ),
          )),
          const SizedBox(width: 14),
          Expanded(flex: 2, child: Column(children: [
            SectionCard(
              title: 'Registration Tips',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _tip(Icons.badge_outlined, 'NID must match national database'),
                _tip(Icons.location_on_outlined, 'GPS coordinates improve fraud detection'),
                _tip(Icons.phone_outlined, 'Phone number used for SMS coupon delivery'),
                _tip(Icons.grass_outlined, 'Farm size determines subsidy allocation'),
              ]),
            ),
          ])),
        ]),
      )),
    ]);
  }

  Widget _field(String label, {String? hint, bool required = false}) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label, hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.green400, width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        labelStyle: const TextStyle(fontSize: 12),
      ),
      style: const TextStyle(fontSize: 13),
      validator: required ? (v) => (v == null || v.isEmpty) ? 'Required' : null : null,
    );
  }

  Widget _dropdownField() {
    return DropdownButtonFormField<String>(
      value: _district,
      hint: const Text('Select District', style: TextStyle(fontSize: 13)),
      decoration: InputDecoration(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(7), borderSide: const BorderSide(color: AppTheme.border)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      items: _districts.map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13)))).toList(),
      onChanged: (v) => setState(() => _district = v),
    );
  }

  Widget _tip(IconData icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(children: [
      Icon(icon, size: 14, color: AppTheme.green600),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppTheme.text2))),
    ]),
  );
}

class _SuccessBanner extends StatelessWidget {
  final VoidCallback onReset;
  const _SuccessBanner({required this.onReset});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      const SizedBox(height: 40),
      Container(
        width: 60, height: 60,
        decoration: const BoxDecoration(color: AppTheme.green50, shape: BoxShape.circle),
        child: const Icon(Icons.check_rounded, color: AppTheme.green600, size: 32),
      ),
      const SizedBox(height: 16),
      const Text('Farmer Registered', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 6),
      const Text('A QR coupon will be generated and sent via SMS.', style: TextStyle(fontSize: 13, color: AppTheme.text2)),
      const SizedBox(height: 24),
      ElevatedButton(
        onPressed: onReset,
        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.green600, foregroundColor: Colors.white),
        child: const Text('Register Another'),
      ),
      const SizedBox(height: 40),
    ]);
  }
}
