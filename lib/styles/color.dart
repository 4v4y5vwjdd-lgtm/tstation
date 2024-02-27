import 'package:flutter/material.dart';

/// Color scheme of the Application
class AppColor {
  /// Default value for the colors
  /// Cannot be nullable due to the original design not meant
  /// to be retrieving the values from API
  /// Only change the type if you have time to fix every type error
  /// across the entire project
  static Color primary = const Color(0xff000000);
  static Color secondary = const Color(0xffffdf0d);
  static Color disabled = const Color(0xff9e9e9e);
  static Color url = const Color(0xff2962ff);
  static Color success = const Color(0xff14a44d);
  static Color warning = const Color(0xffe4a11b);
  static Color error = const Color(0xffdc4c64);
  static Color paragraph = const Color(0xff757575);
  static Color title = const Color(0xff000000);

  static List<String> key = [
    'primary',
    'secondary',
    'disabled',
    'url',
    'success',
    'warning',
    'error',
    'paragraph',
    'title',
  ];
  static void setProperty(String key, Color value) {
    Map<String, Function> update = {
      'primary': () {
        primary = value;
      },
      'secondary': () {
        secondary = value;
      },
      'disabled': () {
        disabled = value;
      },
      'url': () {
        url = value;
      },
      'success': () {
        success = value;
      },
      'warning': () {
        warning = value;
      },
      'error': () {
        error = value;
      },
      'paragraph': () {
        paragraph = value;
      },
      'title': () {
        title = value;
      },
    };
    update[key]!();
  }
}
