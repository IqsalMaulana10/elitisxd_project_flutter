import 'package:flutter/material.dart';
import '../../../constants/colors.dart';
import '../../../theme/app_typography.dart';

/// Header widget yang dipakai di Login dan Register.
/// Menampilkan logo ikon, nama app, judul, dan subtitle.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? logo;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.logo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        logo ?? const SizedBox.shrink(),
        if (logo != null) const SizedBox(height: 16),

        // Title
        Text(title, style: AppTypography.heading3),
        const SizedBox(height: 4),

        // Subtitle
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
