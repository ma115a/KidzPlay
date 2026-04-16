import 'package:brain_bites/helper/win_line_tic_tac_toe_painter.dart';
import 'package:brain_bites/settings_state.dart';
import 'package:flutter/material.dart';

class WinLineTicTacToe extends StatefulWidget {
  final List<int> winLine;
  final Color lineColor;
  final bool isResseting;
  final VoidCallback? onUndrawComplete;
  const WinLineTicTacToe({
    super.key,
    required this.winLine,
    required this.lineColor,
    required this.isResseting,
    this.onUndrawComplete,
  });

  @override
  State<WinLineTicTacToe> createState() => _WinLineTicTacToeState();
}

class _WinLineTicTacToeState extends State<WinLineTicTacToe>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: animationsEnabled.value
          ? Duration(milliseconds: 500)
          : Duration.zero,
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(WinLineTicTacToe oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isResseting && !oldWidget.isResseting) {
      _controller.reverse().then((_) {
        if (widget.onUndrawComplete != null) widget.onUndrawComplete!();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: WinLineTicTacToePainter(
            widget.winLine,
            _curve.value,
            widget.lineColor,
          ),
        );
      },
    );
  }
}
