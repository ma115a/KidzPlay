import 'dart:ui';

import 'package:flutter/material.dart';

class DotsAndBoxesPainter extends CustomPainter {
  int rows;
  int cols;

  double margin;

  List<int> boxOwners;
  List<int> verticalLines;
  List<int> horizontalLines;
  final double animationValue;
  final int? lastMoveIndex;
  final bool? isVertical;

  final bool isResetting;

  int currentPlayer;

  DotsAndBoxesPainter({
    required this.boxOwners,
    required this.rows,
    required this.cols,
    required this.verticalLines,
    required this.horizontalLines,
    required this.margin,
    required this.currentPlayer,
    required this.animationValue,
    this.lastMoveIndex,
    this.isVertical = false,
    required this.isResetting,
  });

  @override
  void paint(Canvas canvas, Size size) {
    double usableWidth = size.width - (margin * 2);

    final double spacing = usableWidth / cols;
    canvas.save();
    canvas.translate(margin, margin);

    final linePaint = Paint()
      ..strokeWidth = 6.0
      ..strokeCap = StrokeCap.round;

    for (int i = 0; i < horizontalLines.length; i++) {
      if (horizontalLines[i] != 0) {
        int r = i ~/ cols;
        int c = i % cols;

        Offset start = Offset(c * spacing, r * spacing);
        Offset end = Offset((c + 1) * spacing, r * spacing);
        linePaint.color = horizontalLines[i] == 1
            ? Colors.blue.withValues(alpha: 0.8)
            : Colors.red.withValues(alpha: 0.8);

        if (isResetting || (!isVertical! && i == lastMoveIndex)) {
          end = Offset.lerp(start, end, animationValue)!;
        }
        canvas.drawLine(start, end, linePaint);
      }
    }

    for (int i = 0; i < verticalLines.length; i++) {
      if (verticalLines[i] != 0) {
        int r = i ~/ (cols + 1);
        int c = i % (cols + 1);

        Offset start = Offset(c * spacing, r * spacing);
        Offset end = Offset(c * spacing, (r + 1) * spacing);
        linePaint.color = verticalLines[i] == 1
            ? Colors.blue.withValues(alpha: 0.8)
            : Colors.red.withValues(alpha: 0.8);
        if (isResetting || (isVertical! && i == lastMoveIndex)) {
          end = Offset.lerp(start, end, animationValue)!;
        }
        canvas.drawLine(start, end, linePaint);
      }
    }

    final dotPaint = Paint()
      ..color = Colors.grey.shade400
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.0;

    final playerAPaint = Paint()..color = Colors.blue.withValues(alpha: 0.3);
    final playerBPaint = Paint()..color = Colors.red.withValues(alpha: 0.3);

    for (int i = 0; i < rows * cols; i++) {
      if (boxOwners[i] != 0) {
        int r = i ~/ cols;
        int c = i % cols;

        Rect rect = Rect.fromLTWH(c * spacing, r * spacing, spacing, spacing);
        canvas.drawRect(rect, boxOwners[i] == 1 ? playerAPaint : playerBPaint);
      }
    }

    for (int r = 0; r <= rows; r++) {
      for (int c = 0; c <= cols; c++) {
        canvas.drawPoints(PointMode.points, [
          Offset(c * spacing, r * spacing),
        ], dotPaint);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
