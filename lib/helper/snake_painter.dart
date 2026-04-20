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
    final paint = Paint()..color = color;

    final double cellW = size.width / 15;
    final double cellH = size.height / 15;

    final foodPaint = Paint()..color = Colors.redAccent;

    double pulse = sin(wobbleProgress * pi * 2) * 2.0;

    canvas.drawCircle(
      Offset(food.dx * cellW + (cellW / 2), food.dy * cellH + (cellH / 2)),
      (cellW / 2) - 4 + pulse,
      foodPaint,
    );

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

      double wobble = sin((wobbleProgress * pi * 2) + (i * 0.8)) * 3.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x + 1, y + 1 + wobble, cellW - 2, cellH - 2),
          const Radius.circular(6),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
