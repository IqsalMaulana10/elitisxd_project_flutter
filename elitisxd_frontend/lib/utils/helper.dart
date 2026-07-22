import 'package:flutter/material.dart';

/// Helper methods for quick UI operations (e.g. snackbars, dialog triggers, keyboard hiding).
class AppHelper {
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  static void dismissKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }
}
