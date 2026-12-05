import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  bool waitingForOtp = false, busy = false;
  String? error;

  Future<void> sendOtp() async {
    setState(() { busy = true; error = null; });
    try {
      final number = phone.text.trim();
      if (!RegExp(r'^\\+[1-9]\\d{7,14}$').hasMatch(number)) {
        throw Exception('Enter phone number with country code, e.g. +91XXXXXXXXXX');
      }
      await Supabase.instance.client.auth.signInWithOtp(phone: number);
      setState(() => waitingForOtp = true);
    } catch (e) { setState(() => error = e.toString()); }
    finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> verifyOtp() async {
    setState(() { busy = true; error = null; });
    try {
      await Supabase.instance.client.auth.verifyOTP(
        phone: phone.text.trim(), token: otp.text.trim(), type: OtpType.sms,
      );
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const HomeScreen()));
    } catch (e) { setState(() => error = 'OTP verification failed. Check the code and try again.'); }
    finally { if (mounted) setState(() => busy = false); }
  }

  @override
  void dispose() { phone.dispose(); otp.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ramavaram GP Survey / గ్రామ సర్వే')),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      const Icon(Icons.account_balance, size: 64, color: Color(0xff176b45)),
      const SizedBox(height: 16),
      const Text('Staff Login / సిబ్బంది లాగిన్', textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 24),
      TextField(controller: phone, keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'Mobile number (+91...)', border: OutlineInputBorder())),
      if (waitingForOtp) ...[
        const SizedBox(height: 16),
        TextField(controller: otp, keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'OTP / ధృవీకరణ కోడ్', border: OutlineInputBorder())),
      ],
      if (error != null) Padding(padding: const EdgeInsets.only(top: 12),
        child: Text(error!, style: const TextStyle(color: Colors.red))),
      const SizedBox(height: 20),
      FilledButton(
        onPressed: busy ? null : (waitingForOtp ? verifyOtp : sendOtp),
        child: Text(busy ? 'Please wait...' : (waitingForOtp ? 'Verify OTP' : 'Send OTP')),
      ),
      const SizedBox(height: 12),
      const Text('Access is limited to mobile numbers approved by the Gram Panchayat Administrator.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
    ]),
  );
}
