import 'package:flutter/material.dart';
import '../../constants/colors.dart';

/// Avatar profil lingkaran dengan placeholder dan border hijau.
class ProfileAvatar extends StatelessWidget {
  final String? imageUrl;
  final double radius;
  final bool showBorder;

  const ProfileAvatar({
    super.key,
    this.imageUrl,
    this.radius = 24,
    this.showBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: showBorder
          ? BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            )
          : null,
      padding: showBorder ? const EdgeInsets.all(2) : null,
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.surfaceLight,
        child: ClipOval(
          child: (imageUrl == null || imageUrl!.trim().isEmpty)
              ? Image.asset(
                  'assets/images/blacklogo.png',
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                )
              : Image.network(
                  imageUrl!,
                  width: radius * 2,
                  height: radius * 2,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return Image.asset(
                      'assets/images/blacklogo.png',
                      width: radius * 2,
                      height: radius * 2,
                      fit: BoxFit.cover,
                    );
                  },
                ),
        ),
      ),
    );
  }
}
