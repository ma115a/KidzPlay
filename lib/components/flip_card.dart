import 'package:flutter/material.dart';
import 'package:brain_bites/settings_state.dart';

class FlipCard extends StatelessWidget {
  final bool isFlipped;
  final Widget front;
  final Widget back;
  const FlipCard({
    super.key,
    required this.isFlipped,
    required this.front,
    required this.back,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: isFlipped ? 3.14159 : 0),
      duration: animationsEnabled.value
          ? const Duration(milliseconds: 400)
          : Duration.zero,
      builder: (context, angle, child) {
        final isFrontSide = angle < 3.14159 / 2;

        return Transform(
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateY(angle),
          alignment: Alignment.center,
          // child: isFrontSide
          //     ? front
          //     : Transform(
          //         transform: Matrix4.identity()..rotateY(3.14159),
          //         alignment: Alignment.center,
          //         child: back,
          //       ),
          child: isFrontSide ? front : back,
        );
      },
    );
  }
}
