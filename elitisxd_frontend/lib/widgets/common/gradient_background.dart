import 'package:flutter/material.dart';
import '../../constants/colors.dart';

/// A premium, modern dark green radial glow background widget.
/// Creates an ambient spotlight effect on a solid black canvas, matching the reference design.
class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          // 1. Ambient lighting top-left soft glow
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-0.8, -0.8),
                  radius: 0.9,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.15), // Soft green glow
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // 2. Main ambient spotlight glow in the lower-middle section
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.0, 0.4),
                  radius: 1.2,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.22), // Spotlight green glow
                    AppColors.primary.withValues(alpha: 0.05), // Smooth transition
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.6, 1.0],
                ),
              ),
            ),
          ),
          // 3. Content overlay
          child,
        ],
      ),
    );
  }
}
