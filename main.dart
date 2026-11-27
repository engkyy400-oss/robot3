import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart';

void main() => runApp(const MaterialApp(home: Home()));

@pragma("vm:entry-point")
void overlayMain() {
  runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: Robot()));
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          child: const Text('Aktifkan Robot'),
          onPressed: () async {
            if (!await FlutterOverlayWindow.isPermissionGranted()) {
              await FlutterOverlayWindow.requestPermission();
              return;
            }
            await FlutterOverlayWindow.showOverlay(
              height: 300,
              width: 300,
              enableDrag: true,
              overlayTitle: 'Robot Chatbot',
              overlayContent: 'Robot aktif',
              alignment: OverlayAlignment.centerLeft,
            );
          },
        ),
      ),
    );
  }
}

class Robot extends StatefulWidget {
  const Robot({super.key});
  @override
  State<Robot> createState() => _RobotState();
}

class _RobotState extends State<Robot> with TickerProviderStateMixin {
  late final AnimationController t =
      AnimationController(vsync: this, duration: const Duration(hours: 1))
        ..repeat();
  bool talking = false;
  String msg = '';
  int count = 0;
  final lines = const [
    'Halo! Aku robotmu 🤖',
    'Lagi gabut ya?',
    'Fitur chat AI segera hadir!',
    'Geser aku ke mana aja~',
  ];

  void talk() {
    setState(() {
      talking = true;
      msg = lines[count % lines.length];
      count++;
    });
    final my = count;
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && my == count) setState(() => talking = false);
    });
  }

  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: talk,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: t,
                builder: (_, __) => CustomPaint(
                  painter: RobotPainter(t.value * 3600, talking),
                ),
              ),
            ),
            Positioned(
              top: 4,
              left: 20,
              right: 20,
              child: AnimatedOpacity(
                opacity: talking ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Colors.black26, blurRadius: 6)
                    ],
                  ),
                  child: Text(
                    msg,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.black87,
                        fontSize: 14,
                        decoration: TextDecoration.none),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RobotPainter extends CustomPainter {
  final double s;
  final bool talking;
  RobotPainter(this.s, this.talking);

  Paint glossy(Rect r, Color light, Color base, Color dark) => Paint()
    ..shader = RadialGradient(
      center: const Alignment(-0.5, -0.6),
      radius: 1.2,
      colors: [light, base, dark],
    ).createShader(r);

  @override
  void paint(Canvas canvas, Size size) {
    final fl = sin(s * 2) * 8;
    final tilt = sin(s * 1.3) * 0.08;
    final sway = sin(s * 3) * 8;

    // bayangan di tanah
    final shW = 90 - fl.abs() * 0 - (fl + 8) * 1.5;
    canvas.drawOval(
      Rect.fromCenter(
          center: Offset(size.width / 2, 280), width: shW, height: 14),
      Paint()..color = Colors.black.withOpacity(0.25),
    );

    canvas.save();
    canvas.translate(size.width / 2, 185 + fl);

    // tangan
    for (final side in [-1.0, 1.0]) {
      final ay = 40 + sin(s * 2.5 + side) * 6;
      final r = Rect.fromCircle(center: Offset(side * 58, ay), radius: 13);
      canvas.drawCircle(Offset(side * 58, ay), 13,
          glossy(r, const Color(0xFFFFB199), const Color(0xFFE5533D),
              const Color(0xFF8E2A1B)));
    }

    // badan
    final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, 42), width: 90, height: 70),
        const Radius.circular(26));
    canvas.drawRRect(
        body,
        glossy(body.outerRect, const Color(0xFFE3EEF7),
            const Color(0xFF9DB6CC), const Color(0xFF4F6B85)));
    canvas.drawCircle(const Offset(0, 42), 9,
        Paint()..color = const Color(0xFF58E0FF).withOpacity(0.5 + 0.5 * sin(s * 4).abs()));

    // kepala (miring)
    canvas.save();
    canvas.translate(0, -30);
    canvas.rotate(tilt);

    // telinga
    for (final side in [-1.0, 1.0]) {
      final r = Rect.fromCircle(center: Offset(side * 66, 0), radius: 11);
      canvas.drawCircle(Offset(side * 66, 0), 11,
          glossy(r, const Color(0xFFFFB199), const Color(0xFFE5533D),
              const Color(0xFF8E2A1B)));
    }

    // antena
    final tip = Offset(sway, -68);
    canvas.drawLine(const Offset(0, -45), tip,
        Paint()..color = const Color(0xFF4F6B85)..strokeWidth = 4);
    canvas.drawCircle(
        tip,
        8,
        glossy(Rect.fromCircle(center: tip, radius: 8),
            const Color(0xFFFFB199), const Color(0xFFE5533D),
            const Color(0xFF8E2A1B)));

    // kepala
    final head = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 120, height: 95),
        const Radius.circular(34));
    canvas.drawRRect(
        head,
        glossy(head.outerRect, const Color(0xFFE3EEF7),
            const Color(0xFF9DB6CC), const Color(0xFF4F6B85)));

    // layar wajah
    final face = RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(0, 2), width: 98, height: 70),
        const Radius.circular(26));
    canvas.drawRRect(
        face,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1B2433), Color(0xFF0B0F18)],
          ).createShader(face.outerRect));

    // mata (kedip)
    final ph = s % 3.5;
    final open = ph < 0.16 ? ((ph - 0.08).abs() / 0.08) : 1.0;
    for (final side in [-1.0, 1.0]) {
      final c = Offset(side * 24, -6);
      final er = Rect.fromCenter(
          center: c, width: 24, height: max(2.0, 26 * open));
      canvas.drawOval(
          er,
          Paint()
            ..shader = const RadialGradient(
              center: Alignment(-0.3, -0.4),
              colors: [Color(0xFFBFF6FF), Color(0xFF29D3F5)],
            ).createShader(er));
      canvas.drawCircle(c.translate(-4, -5 * open), 3 * open,
          Paint()..color = Colors.white);
    }

    // mulut
    final mh = talking ? 5 + (sin(s * 20).abs()) * 12 : 4.0;
    final mouth = RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: Offset(0, 22 + (talking ? mh / 2 - 2 : 0)),
            width: talking ? 26 : 30,
            height: mh),
        const Radius.circular(8));
    canvas.drawRRect(mouth, Paint()..color = const Color(0xFF29D3F5));

    // kilau kepala
    canvas.drawOval(
        Rect.fromCenter(
            center: const Offset(-34, -40), width: 28, height: 10),
        Paint()..color = Colors.white.withOpacity(0.35));

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RobotPainter old) => true;
}
