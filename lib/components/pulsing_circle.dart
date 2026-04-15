import 'package:flutter/material.dart';
import 'package:brain_bites/settings_state.dart';

class PulsingCircle extends StatefulWidget {
  final double size;
  final Color color;
  final Duration delay;
  final Duration duration;
  final double maxProgressScale;
  const PulsingCircle({
    super.key,
    required this.size,
    required this.color,
    this.delay = Duration.zero,
    required this.duration,
    required this.maxProgressScale,
  });
  @override
  State<PulsingCircle> createState() => _PulsingCircleState();
}

class _PulsingCircleState extends State<PulsingCircle> {
  int _pulseKey = 0;

  @override
  Widget build(BuildContext context) {
    // 1. Define the static circle ONCE at the top level
    final staticCircle = Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
    );

    return ValueListenableBuilder<bool>(
      valueListenable: animationsEnabled,
      builder: (context, enabled, _) {
        // If disabled, just return the static circle immediately
        if (!enabled) return staticCircle;

        final int animationMs = widget.duration.inMilliseconds;
        final int delayMs = widget.delay.inMilliseconds;
        final int totalMs = animationMs + delayMs;

        return TweenAnimationBuilder<double>(
          key: ValueKey(_pulseKey),
          duration: Duration(milliseconds: totalMs),
          tween: Tween<double>(begin: 0.0, end: 1.0),
          onEnd: () => setState(() => _pulseKey++),
          builder: (context, value, _) {
            double delayFactor = delayMs / totalMs;
            double progress = 0.0;

            if (value > delayFactor) {
              progress = (value - delayFactor) / (1.0 - delayFactor);
            }

            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (progress > 0)
                  Transform.scale(
                    scale: 1.05 + (progress * widget.maxProgressScale),
                    child: Opacity(
                      opacity: (1.0 - progress).clamp(0.0, 1.0),
                      child: Container(
                        width: widget.size,
                        height: widget.size,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: widget.color.withValues(
                              alpha: 0.12,
                            ), // Subtle ring color
                            width:
                                2.0, // Adjust thickness for a "thicker" or "thinner" ripple
                          ),
                        ),
                      ),
                    ),
                  ),

                // THE STATIC CIRCLE: Placed on top, never moves, never fades
                staticCircle,
              ],
            );
          },
        );
      },
    );
  }
}
