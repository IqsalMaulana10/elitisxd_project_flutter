import 'package:flutter/material.dart';
import 'light_theme.dart';
import 'dark_theme.dart';

/// App theme manager containing references to light and dark theme configurations.
class AppTheme {
  static ThemeData get light => lightTheme;
  static ThemeData get dark => darkTheme;
}
