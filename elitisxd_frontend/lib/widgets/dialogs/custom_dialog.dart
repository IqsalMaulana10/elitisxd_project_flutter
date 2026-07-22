import 'package:flutter/material.dart';
import '../../constants/colors.dart';
import '../../theme/app_typography.dart';

/// Dialog konfirmasi/peringatan yang konsisten dengan dark theme.
class AppDialog extends StatelessWidget {
  final String title;
  final String content;
  final String positiveText;
  final String negativeText;
  final VoidCallback onPositive;
  final VoidCallback? onNegative;
  final bool isDanger;

  const AppDialog({
    super.key,
    required this.title,
    required this.content,
    this.positiveText = 'Ya',
    this.negativeText = 'Batal',
    required this.onPositive,
    this.onNegative,
    this.isDanger = false,
  });

  /// Helper method untuk menampilkan dialog.
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String content,
    String positiveText = 'Ya',
    String negativeText = 'Batal',
    required VoidCallback onPositive,
    bool isDanger = false,
  }) {
    return showDialog(
      context: context,
      builder: (_) => AppDialog(
        title: title,
        content: content,
        positiveText: positiveText,
        negativeText: negativeText,
        onPositive: onPositive,
        isDanger: isDanger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title, style: AppTypography.heading3),
      content: Text(content, style: AppTypography.bodyMedium.copyWith(
        color: AppColors.textSecondary,
      )),
      actions: [
        TextButton(
          onPressed: onNegative ?? () => Navigator.of(context).pop(),
          child: Text(negativeText),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
            onPositive();
          },
          style: isDanger
              ? ElevatedButton.styleFrom(backgroundColor: AppColors.error)
              : null,
          child: Text(positiveText),
        ),
      ],
    );
  }
}
