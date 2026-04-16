import 'package:brain_bites/helper/tic_tac_toe_painter.dart';
import 'package:brain_bites/settings_state.dart';
import 'package:flutter/material.dart';

class AnimatedTicTacToeSymbol extends StatefulWidget {
  final String symbol;
  final bool isResetting;
  final VoidCallback? onUndrawComplete;
  const AnimatedTicTacToeSymbol({
    super.key,
    required this.symbol,
    required this.isResetting,
    this.onUndrawComplete,
  });

  @override
  State<AnimatedTicTacToeSymbol> createState() =>
      _AnimatedTicTacToeSymbolState();
}

class _AnimatedTicTacToeSymbolState extends State<AnimatedTicTacToeSymbol>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _curve;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: animationsEnabled.value
          ? Duration(milliseconds: 400)
          : Duration.zero,
    );
    _curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void didUpdateWidget(AnimatedTicTacToeSymbol oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.symbol == '' && widget.symbol != '') {
      _controller.forward(from: 0.0);
    }

    if (widget.isResetting && !oldWidget.isResetting) {
      _controller.reverse().then((_) {
        if (widget.onUndrawComplete != null) widget.onUndrawComplete!();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _curve,
      builder: (context, child) {
        return CustomPaint(
          size: const Size(80, 80),
          painter: TicTacToePainter(
            widget.symbol,
            _curve.value,
            widget.symbol == 'X'
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.tertiary,
          ),
        );
      },
    );
  }
}
