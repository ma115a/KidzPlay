import 'package:flutter/material.dart';

class WinLineTicTacToePainter extends CustomPainter {
  final List<int> winLine;
  final double progress;
  final Color lineColor;

  WinLineTicTacToePainter(this.winLine, this.progress, this.lineColor);
  @override
  void paint(Canvas canvas, Size size) {
    if (winLine.isEmpty || progress <= 0) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 8.0
      ..strokeCap = StrokeCap.round;

    Offset getCenter(int index) {
      double cellSize = size.width / 3;
      int row = index ~/ 3;
      int col = index % 3;
      return Offset(
        (col * cellSize) + (cellSize / 2),
        (row * cellSize) + (cellSize / 2),
      );
    }

    Offset start = getCenter(winLine.first);
    Offset end = getCenter(winLine.last);

    Offset currentEnd = Offset(
      start.dx + (end.dx - start.dx) * progress,
      start.dy + (end.dy - start.dy) * progress,
    );

    canvas.drawLine(start, currentEnd, paint);
  }

  @override
  bool shouldRepaint(WinLineTicTacToePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
