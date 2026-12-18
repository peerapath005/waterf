import 'package:flutter/material.dart';

class WaterRing extends StatelessWidget {
  final int consumed;
  final int goal;
  const WaterRing({super.key, required this.consumed, required this.goal});

  @override
  Widget build(BuildContext context) {
    final progress = goal <= 0 ? 0.0 : (consumed / goal).clamp(0.0, 1.0);
    return SizedBox(
      width: 218, height: 218,
      child: Stack(alignment: Alignment.center, children: [
        SizedBox(
          width: 208, height: 208,
          child: CircularProgressIndicator(
            value: 1, strokeWidth: 13,
            color: const Color(0xFFE8EAF7),
          ),
        ),
        SizedBox(
          width: 208, height: 208,
          child: CircularProgressIndicator(
            value: progress, strokeWidth: 13,
            strokeCap: StrokeCap.round,
            color: const Color(0xFF13A9DC),
          ),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.water_drop, color: Color(0xFF13A9DC), size: 29),
          const SizedBox(height: 5),
          Text(consumed.toStringAsFixed(0),
            style: const TextStyle(fontSize: 37, fontWeight: FontWeight.w800, color: Color(0xFF092B4C))),
          const Text('มิลลิลิตร', style: TextStyle(color: Colors.blueGrey)),
          const SizedBox(height: 4),
          Text('จากเป้าหมาย ${goal.toString()} ml',
            style: const TextStyle(fontSize: 12, color: Colors.blueGrey)),
        ]),
      ]),
    );
  }
}
