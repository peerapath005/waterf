import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/water_service.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: WaterService().watchEntries(),
    builder: (context, snapshot) {
      final docs = snapshot.data?.docs ?? [];
      return ListView(padding: const EdgeInsets.all(18), children: [
        const Text('ประวัติการดื่มน้ำ', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
        const Text('รายการล่าสุดสูงสุด 50 รายการ', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 12),
        if (docs.isEmpty) const Card(child: Padding(padding: EdgeInsets.all(22), child: Text('ยังไม่มีประวัติการดื่มน้ำ'))),
        ...docs.map((doc) {
          final data = doc.data();
          final ml = (data['ml'] as num?)?.toInt() ?? 0;
          final stamp = data['createdAt'];
          final time = stamp is DateTime ? stamp : (stamp is dynamic && stamp != null ? stamp.toDate() as DateTime : null);
          return Card(child: ListTile(
            leading: const CircleAvatar(backgroundColor: Color(0xFFE4F8FF), child: Icon(Icons.water_drop, color: Color(0xFF13A9DC))),
            title: Text('$ml ml', style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('${data['source'] ?? 'บันทึกเอง'}${time == null ? '' : ' • ${DateFormat('dd/MM/yyyy HH:mm').format(time)}'}'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () async {
                final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                  title: const Text('ลบรายการนี้?'),
                  content: Text('ต้องการลบรายการ $ml ml หรือไม่'),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('ยกเลิก')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('ลบ'))],
                ));
                if (ok == true) await WaterService().deleteEntry(doc.id, ml);
              },
            ),
          ));
        }),
      ]);
    },
  );
}
