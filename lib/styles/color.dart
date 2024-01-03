import 'package:flutter/material.dart';

/// Color scheme of the Application
class AppColor {
  static Color primary = const Color(0xff00affa);

  static Color secondary = const Color(0xffffdf0d);

  static Color hint = const Color(0xff646464);
  static Color disabled = const Color(0xff9e9e9e);
  static Color url = const Color(0xff2962ff);

  static Color success = const Color(0xff14a44d);
  static Color warning = const Color(0xffe4a11b);
  static Color error = const Color(0xffdc4c64);
  static Color paragraph = const Color(0xff757575);

  static List<String> key = [
    'primary',
    'secondary',
    'hint',
    'disabled',
    'url',
    'success',
    'warning',
    'error',
    'paragraph',
  ];
  static void setProperty(String key, Color value) {
    switch (key) {
      case 'primary':
        primary = value;
        break;
      case 'secondary':
        secondary = value;
        break;
      case 'hint':
        hint = value;
        break;
      case 'disabled':
        disabled = value;
        break;
      case 'url':
        url = value;
        break;
      case 'success':
        success = value;
        break;
      case 'warning':
        warning = value;
        break;
      case 'error':
        error = value;
        break;
      case 'paragraph':
        paragraph = value;
        break;
      default:
        throw Exception('Invalid color key: $key');
    }
  }

  static final MaterialColor theme = MaterialColor(AppColor.primary.value, <int, Color>{
    50: const Color(0xFFE0F5FE),
    100: const Color(0xFFB3E7FE),
    200: const Color(0xFF80D7FD),
    300: const Color(0xFF4DC7FC),
    400: const Color(0xFF26BBFB),
    500: AppColor.primary,
    600: const Color(0xFF00A8F9),
    700: const Color(0xFF009FF9),
    800: const Color(0xFF0096F8),
    900: const Color(0xFF0086F6),
  });
}
