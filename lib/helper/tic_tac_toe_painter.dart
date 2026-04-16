import 'package:flutter/material.dart';

class TicTacToePainter extends CustomPainter {
  final String symbol;
  final double progress;
  final Color color;

  TicTacToePainter(this.symbol, this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    if (symbol == 'X') {
      double stroke1Progress = (progress * 2).clamp(0.0, 1.0);
      if (stroke1Progress > 0) {
        canvas.drawLine(
          Offset(size.width * 0.25, size.height * 0.25),
          Offset(
            size.width * (0.25 + 0.5 * stroke1Progress),
            size.height * (0.25 + 0.5 * stroke1Progress),
          ),
          paint,
        );
      }

      if (progress > 0.5) {
        double stroke2Progress = ((progress - 0.5) * 2).clamp(0.0, 1.0);

        canvas.drawLine(
          Offset(size.width * 0.75, size.height * 0.25),
          Offset(
            size.width * (0.75 - 0.5 * stroke2Progress),
            size.height * (0.25 + 0.5 * stroke2Progress),
          ),
          paint,
        );
      }
    } else if (symbol == 'O') {
      final rect = Rect.fromLTRB(
        size.width * 0.22,
        size.height * 0.22,
        size.width * 0.78,
        size.height * 0.78,
      );

      const double startAngle = -1.5708;
      double sweepAngle = -6.28319 * progress;
      if (progress > 0) {
        canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
      }
    } else if (symbol == '') {
      return;
    }
  }

  @override
  bool shouldRepaint(TicTacToePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
