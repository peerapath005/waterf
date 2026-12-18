import 'package:flutter/material.dart';
import '../services/water_service.dart';

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: WaterService().watchDays(),
    builder: (context, snapshot) {
      final docs = snapshot.data?.docs ?? [];
      final completed = docs.where((d) {
        final x = d.data();
        final goal = (x['goalMl'] as num?)?.toInt() ?? 2000;
        final drank = (x['consumedMl'] as num?)?.toInt() ?? 0;
        return goal > 0 && drank >= goal;
      }).length;
      final count = docs.length;
      final achievements = [
        ('เริ่มต้นสุขภาพดี', 'บันทึกการดื่มน้ำอย่างน้อย 1 วัน', count >= 1, Icons.water_drop),
        ('ทำได้ต่อเนื่อง', 'มีข้อมูลการดื่มน้ำ 3 วันขึ้นไป', count >= 3, Icons.calendar_month),
        ('พิชิตเป้าหมาย', 'ดื่มน้ำครบเป้าหมายอย่างน้อย 1 วัน', completed >= 1, Icons.emoji_events),
        ('นักดื่มน้ำสม่ำเสมอ', 'ทำเป้าหมายครบ 5 วัน', completed >= 5, Icons.workspace_premium),
      ];
      return ListView(padding: const EdgeInsets.all(18), children: [
        const Text('ความสำเร็จของฉัน', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
        const Text('สะสมความสำเร็จจากข้อมูลที่บันทึกไว้', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 14),
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Row(children: [
          const Icon(Icons.emoji_events, color: Colors.amber, size: 42),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('วันที่ดื่มน้ำครบเป้าหมาย', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('$completed วัน', style: const TextStyle(fontSize: 25, color: Color(0xFF087A9D), fontWeight: FontWeight.w800)),
          ])),
        ]))),
        ...achievements.map((a) => Card(child: ListTile(
          leading: CircleAvatar(backgroundColor: a.$3 ? const Color(0xFFDFF7EA) : const Color(0xFFF0F1F6), child: Icon(a.$4, color: a.$3 ? Colors.green : Colors.grey)),
          title: Text(a.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(a.$2),
          trailing: Icon(a.$3 ? Icons.check_circle : Icons.lock_outline, color: a.$3 ? Colors.green : Colors.grey),
        ))),
      ]);
    },
  );
}
