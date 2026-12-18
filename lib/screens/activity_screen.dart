import 'package:flutter/material.dart';
import '../services/water_service.dart';
import '../services/weather_service.dart';
import '../models/weather_info.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});
  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}
class _ActivityScreenState extends State<ActivityScreen> {
  final service = WaterService();
  final minutes = TextEditingController(text: '30');
  WeatherInfo? weather;
  String? weatherError;
  bool loadingWeather = false;
  String activity = 'เดินเร็ว';
  String intensity = 'ปานกลาง';

  int get extraMl {
    final m = int.tryParse(minutes.text) ?? 30;
    final rate = intensity == 'เบา' ? 3 : intensity == 'หนัก' ? 8 : 5;
    return (m * rate).clamp(0, 1000);
  }

  Future<void> loadWeather() async {
    setState(() { loadingWeather = true; weatherError = null; });
    try {
      final result = await WeatherService().getCurrentWeather();
      if (!mounted) return;
      setState(() => weather = result);
      final profile = await service.getProfile();
      final weight = (profile['weightKg'] as num?)?.toDouble() ?? 60;
      final base = (weight * 35).round().clamp(1500, 4000);
      final today = await service.watchToday().first;
      final activityExtra = (today['activityExtraMl'] as num?)?.toInt() ?? 0;
      await service.setGoal(baseGoal: base, weatherExtra: result.suggestedExtraMl, activityExtra: activityExtra);
    } catch (e) {
      setState(() => weatherError = e.toString());
    } finally {
      if (mounted) setState(() => loadingWeather = false);
    }
  }

  @override
  void dispose() { minutes.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
    const Text('กิจกรรมและสภาพอากาศ', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
    const Text('ใช้ข้อมูลประจำวันเพื่อช่วยปรับเป้าหมาย', style: TextStyle(color: Colors.blueGrey)),
    const SizedBox(height: 16),
    Card(child: Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
     const Row(children: [Icon(Icons.cloud, color: Color(0xFF13A9DC)), SizedBox(width: 8),Text('สภาพอากาศปัจจุบัน',style: TextStyle( fontWeight: FontWeight.bold, fontSize: 17,),)]),
      const SizedBox(height: 12),
      if (weather == null) const Text('กดปุ่มเพื่อตรวจสอบสภาพอากาศจากตำแหน่งปัจจุบัน'),
      if (weather != null) ...[
        Text('${weather!.temperature.toStringAsFixed(1)}°C', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF087A9D))),
        Text('${weather!.description} • ความชื้น ${weather!.humidity}%'),
        Text('คำแนะนำเพิ่มเติมประมาณ +${weather!.suggestedExtraMl} ml', style: const TextStyle(color: Color(0xFF087A9D), fontWeight: FontWeight.w600)),
      ],
      if (weatherError != null) Text(weatherError!, style: const TextStyle(color: Colors.red, fontSize: 12)),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: loadingWeather ? null : loadWeather, icon: const Icon(Icons.refresh), label: Text(loadingWeather ? 'กำลังตรวจสอบ...' : 'ตรวจสอบอากาศและปรับเป้าหมาย')),
      const Text('ใช้ Open-Meteo และตำแหน่งอุปกรณ์ ต้องอนุญาต Location ก่อน', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
    ]))),
    const SizedBox(height: 14),
    Card(child: Padding(padding: const EdgeInsets.all(17), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('บันทึกกิจกรรม', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(
        value: activity,
        decoration: const InputDecoration(labelText: 'ประเภทกิจกรรม'),
        items: ['เดินเร็ว', 'วิ่ง', 'ปั่นจักรยาน', 'ฟิตเนส', 'กีฬาอื่น ๆ'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => activity = v ?? activity),
      ),
      const SizedBox(height: 10),
      DropdownButtonFormField<String>(
        value: intensity,
        decoration: const InputDecoration(labelText: 'ความหนัก'),
        items: ['เบา', 'ปานกลาง', 'หนัก'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) => setState(() => intensity = v ?? intensity),
      ),
      const SizedBox(height: 10),
      TextField(controller: minutes, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'ระยะเวลา (นาที)'), onChanged: (_) => setState(() {})),
      const SizedBox(height: 12),
      Text('คำแนะนำเพื่อใช้เป็นค่าประมาณ: +$extraMl ml', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF087A9D))),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: () async {
        final m = int.tryParse(minutes.text);
        if (m == null || m < 1 || m > 600) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('กรุณากรอกเวลาระหว่าง 1–600 นาที')));
          return;
        }
        await service.addActivity(title: activity, minutes: m, intensity: intensity, extraMl: extraMl);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('บันทึกกิจกรรมและปรับเป้าหมายแล้ว')));
      }, icon: const Icon(Icons.add), label: const Text('บันทึกกิจกรรม')),
    ]))),
    const SizedBox(height: 10),
    const Text('หมายเหตุ: ค่าปรับเพิ่มเป็นเพียงค่าประมาณ ไม่ใช่คำแนะนำทางการแพทย์ ผู้ที่มีข้อจำกัดการดื่มน้ำควรปฏิบัติตามคำแนะนำของแพทย์', style: TextStyle(fontSize: 11, color: Colors.blueGrey)),
  ]);
}
