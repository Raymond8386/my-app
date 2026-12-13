import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';

const cyan = Color(0xFF00E5FF);
const purple = Color(0xFFB388FF);

void main() => runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF05070F),
      ),
      home: const Home(),
    ));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late final AnimationController spin =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))
        ..repeat();
  final started = DateTime.now();

  @override
  void dispose() {
    spin.dispose();
    super.dispose();
  }

  String two(int n) => n.toString().padLeft(2, '0');

  Widget card(String label, String value) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cyan.withAlpha(15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cyan.withAlpha(80)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: purple, fontSize: 12)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(color: cyan, fontSize: 18)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final px = mq.size * mq.devicePixelRatio;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(20), children: [
          const Text('TRUNG TÂM HỆ THỐNG',
              textAlign: TextAlign.center,
              style: TextStyle(color: cyan, fontSize: 20, letterSpacing: 3)),
          const SizedBox(height: 24),
          AnimatedBuilder(
            animation: spin,
            builder: (_, __) {
              final now = DateTime.now();
              final up = now.difference(started);
              return Column(children: [
                SizedBox.square(
                  dimension: 220,
                  child: CustomPaint(
                    painter: Ring(spin.value),
                    child: Center(
                      child: Text(
                        '${two(now.hour)}:${two(now.minute)}:${two(now.second)}',
                        style: const TextStyle(fontFamily: 'Menlo', fontSize: 28),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: card('THỜI GIAN MỞ APP',
                      '${two(up.inMinutes)}:${two(up.inSeconds % 60)}'),
                ),
              ]);
            },
          ),
          card('HỆ ĐIỀU HÀNH', 'iOS ${Platform.operatingSystemVersion}'),
          card('SỐ NHÂN CPU', '${Platform.numberOfProcessors}'),
          card('MÀN HÌNH', '${px.width.round()} × ${px.height.round()} px'),
        ]),
      ),
    );
  }
}

class Ring extends CustomPainter {
  Ring(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < 3; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 4
        ..color = i.isEven ? cyan : purple;
      final rect = Rect.fromCircle(center: center, radius: 104.0 - i * 14);
      final start = t * 2 * pi * (i.isEven ? 1 : -1) + i;
      canvas.drawArc(rect, start, 1.8, false, paint);
      canvas.drawArc(rect, start + pi, 1.8, false, paint);
    }
  }

  @override
  bool shouldRepaint(Ring old) => old.t != t;
}
