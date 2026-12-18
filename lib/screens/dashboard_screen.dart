import 'package:flutter/material.dart';
import '../services/water_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final service = WaterService();
    return StreamBuilder<Map<String, dynamic>>(
      stream: service.watchToday(),
      builder: (context, snapshot) {
        final d = snapshot.data ?? {};
        final consumed = (d['consumedMl'] as num?)?.toInt() ?? 0;
        final goal = (d['goalMl'] as num?)?.toInt() ?? 2000;
        final percent = goal == 0 ? 0.0 : (consumed / goal).clamp(0.0, 1.0);
        return ListView(padding: const EdgeInsets.fromLTRB(18, 12, 18, 24), children: [
          Row(children: [
            const Icon(Icons.water_drop, color: Color(0xFF13A9DC), size: 30),
            const SizedBox(width: 8),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('HydroFlow', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
              Text('Dashboard', style: TextStyle(color: Colors.blueGrey, fontSize: 12)),
            ])),
            const Chip(avatar: Icon(Icons.water_drop, color: Color(0xFF13A9DC), size: 16), label: Text('วันนี้')),
          ]),
          const SizedBox(height: 16),
          Card(child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFFE4F8FF), Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight)),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('ความคืบหน้าวันนี้', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('${(percent * 100).round()}%', style: const TextStyle(color: Color(0xFF087A9D), fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 16),
              SizedBox(width: 210, height: 210, child: Stack(alignment: Alignment.center, children: [
                SizedBox(width: 200, height: 200, child: CircularProgressIndicator(value: 1, strokeWidth: 13, color: const Color(0xFFE8EAF7))),
                SizedBox(width: 200, height: 200, child: CircularProgressIndicator(value: percent, strokeWidth: 13, strokeCap: StrokeCap.round, color: const Color(0xFF13A9DC))),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.water_drop, color: Color(0xFF13A9DC), size: 28),
                  Text('$consumed', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
                  const Text('ml ที่ดื่มแล้ว', style: TextStyle(color: Colors.blueGrey)),
                  Text('จาก $goal ml', style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
                ]),
              ])),
              const SizedBox(height: 8),
              Text(consumed >= goal ? 'ยอดเยี่ยม! ถึงเป้าหมายแล้ว' : 'เหลืออีก ${(goal-consumed).clamp(0, goal)} ml', style: const TextStyle(color: Color(0xFF087A9D), fontWeight: FontWeight.w600)),
            ]),
          )),
          const SizedBox(height: 16),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('รายละเอียดเป้าหมายวันนี้', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            _row('เป้าหมายพื้นฐาน', '${d['baseGoalMl'] ?? 2000} ml', Icons.person_outline),
            _row('ปรับตามสภาพอากาศ', '+${d['weatherExtraMl'] ?? 0} ml', Icons.wb_sunny_outlined),
            _row('ปรับตามกิจกรรม', '+${d['activityExtraMl'] ?? 0} ml', Icons.directions_run),
            const Divider(),
            _row('เป้าหมายรวม', '$goal ml', Icons.flag_outlined),
          ]))),
          const SizedBox(height: 16),
          const Text('บันทึกดื่มน้ำด่วน', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(children: [
            _quick(context, service, 200, 'แก้วเล็ก', Icons.local_drink),
            _quick(context, service, 350, 'แก้วปกติ', Icons.coffee),
            _quick(context, service, 500, 'ขวดน้ำ', Icons.water_drop),
          ]),
        ]);
      },
    );
  }

  Widget _row(String title, String value, IconData icon) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [Icon(icon, color: const Color(0xFF13A9DC)), const SizedBox(width: 9), Expanded(child: Text(title)), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF087A9D)))]),
  );

  Widget _quick(BuildContext context, WaterService service, int ml, String label, IconData icon) => Expanded(
    child: Padding(padding: const EdgeInsets.only(right: 7), child: OutlinedButton(
      onPressed: () async {
        try {
          await service.addWater(ml, source: label);
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('บันทึก $ml ml แล้ว')));
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
        }
      },
      child: Column(children: [Icon(icon), Text('+$ml ml', style: const TextStyle(fontWeight: FontWeight.bold)), Text(label, style: const TextStyle(fontSize: 11))]),
    )),
  );
}
