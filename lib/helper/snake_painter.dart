import 'dart:math';

import 'package:brain_bites/settings_state.dart';
import 'package:flutter/material.dart';

class SnakePainter extends CustomPainter {
  final List<Offset> snake;
  final double wobbleProgress;
  final double moveProgress;
  final Offset direction;
  final Color color;
  final Offset? previousTail;

  final Offset food;

  SnakePainter(
    this.snake,
    this.wobbleProgress,
    this.moveProgress,
    this.direction,
    this.color,
    this.food,
    this.previousTail,
  );

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (size.width / 15) * 0.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Path path = Path();

    final double cellW = size.width / 15;
    final double cellH = size.height / 15;

    // final foodPaint = Paint()..color = Colors.redAccent;

    // double pulse = sin(wobbleProgress * pi * 2) * 2.0;

    // canvas.drawCircle(
    //   Offset(food.dx * cellW + (cellW / 2), food.dy * cellH + (cellH / 2)),
    //   (cellW / 2) - 4 + (animationsEnabled.value ? pulse : 0),
    //   foodPaint,
    // );

    List<Offset> points = [];
    for (int i = 0; i < snake.length; i++) {
      double x, y;
      if (i == 0) {
        x = (snake[i].dx - (direction.dx * (1.0 - moveProgress))) * cellW;
        y = (snake[i].dy - (direction.dy * (1.0 - moveProgress))) * cellH;
      } else {
        double diffX = snake[i - 1].dx - snake[i].dx;
        double diffY = snake[i - 1].dy - snake[i].dy;
        x = (snake[i].dx + (diffX * moveProgress)) * cellW;
        y = (snake[i].dy + (diffY * moveProgress)) * cellH;
      }
      double damping = i == 0 ? 0.0 : 1.0;
      double wave = sin((wobbleProgress * pi * 2) - (i * 3)) * 2.0 * damping;
      y += direction.dx.abs() * (animationsEnabled.value ? wave : 1);
      x += direction.dy.abs() * (animationsEnabled.value ? wave : 1);
      points.add(Offset(x + cellW / 2, y + cellH / 2));
    }
    if (previousTail != null) {
      double diffX = snake.last.dx - previousTail!.dx;
      double diffY = snake.last.dy - previousTail!.dy;

      double tx = (previousTail!.dx + (diffX * moveProgress)) * cellW;
      double ty = (previousTail!.dy + (diffY * moveProgress)) * cellH;

      // Match the wobble for the tail segment
      double tailWave =
          sin((wobbleProgress * pi * 2) - (snake.length * 3.0)) * 2.0;
      ty += direction.dx.abs() * (animationsEnabled.value ? tailWave : 1);
      tx += direction.dy.abs() * (animationsEnabled.value ? tailWave : 1);

      points.add(Offset(tx + cellW / 2, ty + cellH / 2));
    }

    path.moveTo(points.first.dx, points.first.dy);

    for (int i = 0; i < points.length - 1; i++) {
      var xc = (points[i].dx + points[i + 1].dx) / 2;
      var yc = (points[i].dy + points[i + 1].dy) / 2;
      path.quadraticBezierTo(points[i].dx, points[i].dy, xc, yc);
    }

    path.lineTo(points.last.dx, points.last.dy);

    canvas.drawPath(path, paint);

    final headPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    double headRadius = (cellW / 2) * 0.7;

    canvas.drawCircle(points.first, headRadius, headPaint);

    if (points.isNotEmpty) {
      final eyePaint = Paint()..color = Colors.white;
      final pupilPaint = Paint()..color = Colors.black;

      double lookX = direction.dx * (headRadius * 0.4);
      double lookY = direction.dy * (headRadius * 0.4);

      double sideX = direction.dy.abs() * (headRadius * 0.35);
      double sideY = direction.dx.abs() * (headRadius * 0.35);

      for (int side = -1; side <= 1; side += 2) {
        Offset eyeCenter = Offset(
          points.first.dx + lookX + (sideX * side),
          points.first.dy + lookY + (sideY * side),
        );

        canvas.drawCircle(eyeCenter, headRadius * 0.2, eyePaint);
        canvas.drawCircle(
          Offset(
            eyeCenter.dx + (direction.dx * 1.5),
            eyeCenter.dy + (direction.dy * 1.5),
          ),
          headRadius * 0.1,
          pupilPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
