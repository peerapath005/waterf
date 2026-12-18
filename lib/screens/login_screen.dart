import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  final VoidCallback onLoggedIn;
  const LoginScreen({super.key, required this.onLoggedIn});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final auth = AuthService();
  bool register = false, busy = false;
  String? error;

  Future<void> submit() async {
    setState(() { busy = true; error = null; });
    try {
      if (register) {
        await auth.register(email.text, password.text);
      } else {
        await auth.signIn(email.text, password.text);
      }
      widget.onLoggedIn();
    } catch (e) {
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  void dispose() { email.dispose(); password.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(
        children: [
          const SizedBox(height: 35),
          Container(width: 92, height: 92, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0xFF13A9DC), width: 3)), child: const Icon(Icons.water_drop, size: 48, color: Color(0xFF13A9DC))),
          const SizedBox(height: 12),
          const Text('HydroFlow', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
          const Text('ดื่มน้ำอย่างสมดุลในทุกวัน', style: TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 28),
          Card(child: Padding(padding: const EdgeInsets.all(22), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(register ? 'สมัครสมาชิก' : 'เข้าสู่ระบบ', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'อีเมล', prefixIcon: Icon(Icons.mail_outline))),
            const SizedBox(height: 12),
            TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'รหัสผ่านอย่างน้อย 6 ตัว', prefixIcon: Icon(Icons.lock_outline))),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: const TextStyle(color: Colors.red, fontSize: 12))),
            const SizedBox(height: 16),
            FilledButton(onPressed: busy ? null : submit, child: Text(busy ? 'กำลังดำเนินการ...' : (register ? 'สมัครสมาชิก' : 'เข้าสู่ระบบ'))),
            TextButton(onPressed: () => setState(() { register = !register; error = null; }), child: Text(register ? 'มีบัญชีแล้ว? เข้าสู่ระบบ' : 'ยังไม่มีบัญชี? สมัครสมาชิก')),
          ]))),
        ],
      )),
    ))),
  );
}
