import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart'; 
import 'dart:math' as math; 

class StopWatchPage extends StatefulWidget {
  const StopWatchPage({super.key}); 
  @override
  State<StopWatchPage> createState() => _StopWatchPageState();
}

class _StopWatchPageState extends State<StopWatchPage> with TickerProviderStateMixin {
  late AnimationController _controller;
  late Ticker _ticker;
  Duration _elapsed = Duration.zero;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
    _ticker = createTicker((Duration elapsed) { 
      if (_isRunning) {
        setState(() {
          _elapsed = elapsed;
        });
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() {
      _isRunning = !_isRunning;
      if (_isRunning) {
        _ticker.start();
      } else {
        _ticker.stop();
      }
    });
  }

  String _formatTime(Duration d) {
    final ms = (d.inMilliseconds % 1000) ~/ 10;
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    return "$m:$s.${ms.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.black54),
            onPressed: () {},
          ),
        ],
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          Center(
            child: SizedBox(
              width: 260,
              height: 260,
              child: CustomPaint(
                painter: _StopwatchPainter(_elapsed),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _formatTime(_elapsed),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          // Play button
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 32),
                child: FloatingActionButton(
                  backgroundColor: Colors.blue, 
                  onPressed: _toggle,
                  elevation: 4,
                  child: Icon(_isRunning ? Icons.pause : Icons.play_arrow, size: 36),
                ),
              ),
            ),
          ),
        ],
      ),      
    );
  }
}

class _StopwatchPainter extends CustomPainter {
  final Duration elapsed;
  _StopwatchPainter(this.elapsed);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final paintCircle = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    final paintBorder = Paint()
      ..color = Colors.black12
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw stopwatch face
    canvas.drawCircle(center, radius, paintCircle);
    canvas.drawCircle(center, radius, paintBorder);

    // Draw tick marks
    final tickPaint = Paint()
      ..color = Colors.black26
      ..strokeWidth = 2;
    for (int i = 0; i < 60; i++) {
      final angle = (i * 6) * 3.1415926535 / 180;
      final p1 = Offset(center.dx + (radius - 8) * Math.sin(angle), center.dy - (radius - 8) * Math.cos(angle));
      final p2 = Offset(center.dx + radius * Math.sin(angle), center.dy - radius * Math.cos(angle));
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Draw hand (seconds)
    final seconds = elapsed.inMilliseconds / 1000.0;
    final secAngle = (seconds * 6) * 3.1415926535 / 180;
    final secHand = Paint()
      ..color = Colors.blue
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, Offset(center.dx + (radius - 30) * Math.sin(secAngle), center.dy - (radius - 30) * Math.cos(secAngle)), secHand);

    // Draw sub-dial (minutes)
    final subRadius = 40.0;
    final subCenter = Offset(center.dx, center.dy + radius / 2);
    final subBorder = Paint()
      ..color = Colors.black12
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(subCenter, subRadius, Paint()..color = Colors.white..style = PaintingStyle.fill);
    canvas.drawCircle(subCenter, subRadius, subBorder);
    final subTickPaint = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1;
    for (int i = 0; i < 12; i++) {
      final angle = (i * 30) * 3.1415926535 / 180;
      final p1 = Offset(subCenter.dx + (subRadius - 6) * Math.sin(angle), subCenter.dy - (subRadius - 6) * Math.cos(angle));
      final p2 = Offset(subCenter.dx + subRadius * Math.sin(angle), subCenter.dy - subRadius * Math.cos(angle));
      canvas.drawLine(p1, p2, subTickPaint);
    }
    // Sub-dial hand (minutes)
    final minutes = (elapsed.inSeconds / 60.0);
    final minAngle = (minutes * 30) * 3.1415926535 / 180;
    final minHand = Paint()
      ..color = Colors.black
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(subCenter, Offset(subCenter.dx + (subRadius - 12) * Math.sin(minAngle), subCenter.dy - (subRadius - 12) * Math.cos(minAngle)), minHand);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Helper for math functions
class Math {
  static double sin(double radians) => math.sin(radians);
  static double cos(double radians) => math.cos(radians);
  static double toRadians(double deg) => deg * math.pi / 180;
}
