import 'package:flutter/material.dart';
import 'dart:math';

class RadarChartHUD extends StatelessWidget {
  final Map<String, dynamic> stats;
  final Color color;

  const RadarChartHUD({super.key, required this.stats, required this.color});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(250, 250),
      painter: RadarPainter(stats: stats, color: color),
    );
  }
}

class RadarPainter extends CustomPainter {
  final Map<String, dynamic> stats;
  final Color color;

  RadarPainter({required this.stats, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final keys = ['intelligence', 'strength', 'speed', 'durability', 'power', 'combat'];
    final angleStep = (pi * 2) / keys.length;

    // 1. Desenhar a Grade (Hexágono)
    final gridPaint = Paint()
      ..color = Colors.white10
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var i = 1; i <= 4; i++) {
      final r = (radius / 4) * i;
      final path = Path();
      for (var j = 0; j < keys.length; j++) {
        final x = center.dx + r * cos(angleStep * j - pi / 2);
        final y = center.dy + r * sin(angleStep * j - pi / 2);
        if (j == 0) path.moveTo(x, y); else path.lineTo(x, y);
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // 2. Desenhar os Eixos
    for (var i = 0; i < keys.length; i++) {
      final x = center.dx + radius * cos(angleStep * i - pi / 2);
      final y = center.dy + radius * sin(angleStep * i - pi / 2);
      canvas.drawLine(center, Offset(x, y), gridPaint);
    }

    // 3. Desenhar a Área de Poder
    final areaPaint = Paint()
      ..color = color.withAlpha(80)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final areaPath = Path();
    for (var i = 0; i < keys.length; i++) {
      final value = (int.tryParse(stats[keys[i]].toString()) ?? 0) / 100.0;
      final r = radius * value;
      final x = center.dx + r * cos(angleStep * i - pi / 2);
      final y = center.dy + r * sin(angleStep * i - pi / 2);
      if (i == 0) areaPath.moveTo(x, y); else areaPath.lineTo(x, y);
    }
    areaPath.close();

    canvas.drawPath(areaPath, areaPaint);
    canvas.drawPath(areaPath, borderPaint);

    // 4. Desenhar os Rótulos (Labels)
    const textStyle = TextStyle(color: Colors.white38, fontSize: 8, fontWeight: FontWeight.bold);
    for (var i = 0; i < keys.length; i++) {
      final x = center.dx + (radius + 20) * cos(angleStep * i - pi / 2);
      final y = center.dy + (radius + 15) * sin(angleStep * i - pi / 2);

      final textPainter = TextPainter(
        text: TextSpan(text: keys[i].substring(0, 3).toUpperCase(), style: textStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(canvas, Offset(x - textPainter.width / 2, y - textPainter.height / 2));
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}