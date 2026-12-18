import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/water_service.dart';
import '../services/notification_service.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback onSignedOut;
  const SettingsScreen({super.key, required this.onSignedOut});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  final name = TextEditingController();
  final weight = TextEditingController(text: '60');
  final age = TextEditingController(text: '20');
  bool reminder = false;
  bool loaded = false;

  Future<void> load() async {
    final p = await WaterService().getProfile();
    if (!mounted) return;
    name.text = p['name']?.toString() ?? '';
    weight.text = (p['weightKg'] ?? 60).toString();
    age.text = (p['age'] ?? 20).toString();
    setState(() => loaded = true);
  }

  @override
  void initState() { super.initState(); load(); }
  @override
  void dispose() { name.dispose(); weight.dispose(); age.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final email = AuthService().currentUser?.email ?? '';
    return ListView(padding: const EdgeInsets.all(18), children: [
      const Text('ตั้งค่า', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
      const SizedBox(height: 12),
      Card(child: Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const CircleAvatar(radius: 28, backgroundColor: Color(0xFFDDF6FF), child: Icon(Icons.person, color: Color(0xFF087A9D), size: 32)),
        const SizedBox(height: 8),
        Text(email, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(controller: name, decoration: const InputDecoration(labelText: 'ชื่อที่แสดง')),
        const SizedBox(height: 10),
        TextField(controller: weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'น้ำหนัก (กิโลกรัม)')),
        const SizedBox(height: 10),
        TextField(controller: age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'อายุ (ปี)')),
        const SizedBox(height: 12),
        FilledButton(onPressed: !loaded ? null : () async {
          final kg = double.tryParse(weight.text);
          final years = int.tryParse(age.text);
          if (kg == null || kg < 1 || kg > 300 || years == null || years < 1 || years > 120) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('กรุณาตรวจสอบน้ำหนักและอายุ')));
            return;
          }
          await WaterService().saveProfile(name: name.text.trim(), weightKg: kg, age: years);
          final today = await WaterService().watchToday().first;
          final base = (kg * 35).round().clamp(1500, 4000);
          await WaterService().setGoal(
            baseGoal: base,
            weatherExtra: (today['weatherExtraMl'] as num?)?.toInt() ?? 0,
            activityExtra: (today['activityExtraMl'] as num?)?.toInt() ?? 0,
          );
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('บันทึกข้อมูลและปรับเป้าหมายแล้ว')));
        }, child: const Text('บันทึกโปรไฟล์')),
      ]))),
      const SizedBox(height: 12),
      Card(child: SwitchListTile(
        value: reminder,
        onChanged: (v) async {
          setState(() => reminder = v);
          if (v) {
            await NotificationService.instance.enableHourlyReminder();
          } else {
            await NotificationService.instance.disableReminder();
          }
        },
        secondary: const Icon(Icons.notifications_active_outlined, color: Color(0xFF13A9DC)),
        title: const Text('แจ้งเตือนดื่มน้ำทุก 1 ชั่วโมง'),
        subtitle: const Text('การแจ้งเตือนเป็นระยะบน Android'),
      )),
      Card(child: ListTile(
        leading: const Icon(Icons.notifications, color: Color(0xFF13A9DC)),
        title: const Text('ทดสอบการแจ้งเตือน'),
        onTap: () async {
          await NotificationService.instance.showTestReminder();
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ส่งคำขอแจ้งเตือนแล้ว')));
        },
      )),
      const Padding(padding: EdgeInsets.all(8), child: Text('สูตรเริ่มต้นในตัวอย่างใช้ 35 ml ต่อน้ำหนัก 1 kg และจำกัดช่วง 1,500–4,000 ml ก่อนปรับเพิ่มตามอากาศ/กิจกรรม ค่านี้เป็นเพียงค่าประมาณ ไม่เหมาะกับทุกคน', style: TextStyle(fontSize: 11, color: Colors.blueGrey))),
      OutlinedButton.icon(
        onPressed: () async { await AuthService().signOut(); widget.onSignedOut(); },
        icon: const Icon(Icons.logout), label: const Text('ออกจากระบบ'),
        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
      ),
    ]);
  }
}
