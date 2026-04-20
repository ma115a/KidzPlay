import 'dart:math';

import 'package:flutter/material.dart';

class SnakePainter extends CustomPainter {
  final List<Offset> snake;
  final double wobbleProgress;
  final double moveProgress;
  final Offset direction;
  final Color color;

  final Offset food;

  SnakePainter(
    this.snake,
    this.wobbleProgress,
    this.moveProgress,
    this.direction,
    this.color,
    this.food,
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

    final foodPaint = Paint()..color = Colors.redAccent;

    double pulse = sin(wobbleProgress * pi * 2) * 2.0;

    canvas.drawCircle(
      Offset(food.dx * cellW + (cellW / 2), food.dy * cellH + (cellH / 2)),
      (cellW / 2) - 4 + pulse,
      foodPaint,
    );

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
      double wave = sin((wobbleProgress * pi * 2) - (i * 10)) * 2.0 * damping;
      y += direction.dx.abs() * wave;
      x += direction.dy.abs() * wave;
      points.add(Offset(x + cellW / 2, y + cellH / 2));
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
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
