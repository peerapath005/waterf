import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/water_service.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});
  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: WaterService().watchDays(),
    builder: (context, snapshot) {
      final docs = snapshot.data?.docs ?? [];
      final ordered = docs.reversed.toList();
      final values = ordered.map((d) => ((d.data()['consumedMl'] as num?) ?? 0).toDouble()).toList();
      final avg = values.isEmpty ? 0.0 : values.reduce((a,b) => a+b) / values.length;
      return ListView(padding: const EdgeInsets.all(18), children: [
        const Text('สถิติการดื่มน้ำ', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
        const Text('สรุปข้อมูลย้อนหลังสูงสุด 14 วัน', style: TextStyle(color: Colors.blueGrey)),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ค่าเฉลี่ยปริมาณน้ำที่ดื่ม', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('${avg.round()} ml/วัน', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Color(0xFF087A9D))),
          const SizedBox(height: 16),
          SizedBox(height: 220, child: BarChart(BarChartData(
            maxY: (values.isEmpty ? 2500.0 : values.reduce((a,b) => a>b?a:b) * 1.2).clamp(1000.0, 6000.0).toDouble(),
            alignment: BarChartAlignment.spaceAround,
            gridData: const FlGridData(show: true, drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 38)),
              bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (v, meta) => Padding(padding: const EdgeInsets.only(top: 7), child: Text('${v.toInt()+1}', style: const TextStyle(fontSize: 10))))),
            ),
            barGroups: List.generate(values.isEmpty ? 7 : values.length, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: values.isEmpty ? 0 : values[i], width: 16, color: const Color(0xFF13A9DC), borderRadius: BorderRadius.circular(5))])),
          ))),
        ]))),
        const SizedBox(height: 12),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Text('จำนวนวันที่มีข้อมูล: ${docs.length} วัน'))),
      ]);
    },
  );
}
