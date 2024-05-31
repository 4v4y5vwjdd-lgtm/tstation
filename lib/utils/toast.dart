import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../styles/color.dart';

class AppToast {
  /// Displays a toast with [message] at the [position] of the screen with the durating [length].
  static void info(
    String message, {
    Toast? length = Toast.LENGTH_SHORT,
    ToastGravity? position = ToastGravity.BOTTOM,
  }) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 1,
      textColor: Colors.white,
      backgroundColor: AppColor.paragraph.withOpacity(0.7),
      fontSize: 18.0,
    );
  }

  /// Displays a toast with [message] at the [position] of the screen with the durating [length].
  static void warn(
    String message, {
    Toast? length = Toast.LENGTH_SHORT,
    ToastGravity? position = ToastGravity.BOTTOM,
  }) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: length,
      gravity: position,
      timeInSecForIosWeb: 1,
      textColor: Colors.white,
      backgroundColor: AppColor.paragraph.withOpacity(0.7),
      fontSize: 16.0,
    );
  }

  /// Displays a toast with [message] at the [position] of the screen with the durating [length].
  static void alert(
    String message, {
    Toast? length = Toast.LENGTH_SHORT,
    ToastGravity? position = ToastGravity.BOTTOM,
  }) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: length,
      gravity: position,
      timeInSecForIosWeb: 1,
      textColor: Colors.white,
      backgroundColor: AppColor.paragraph.withOpacity(0.7),
      fontSize: 16.0,
    );
  }

  /// Displays a toast with [message] at the [position] of the screen with the durating [length].
  static void success(
    String message, {
    Toast? length = Toast.LENGTH_SHORT,
    ToastGravity? position = ToastGravity.BOTTOM,
  }) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: length,
      gravity: position,
      timeInSecForIosWeb: 1,
      textColor: Colors.white,
      backgroundColor: AppColor.paragraph.withOpacity(0.7),
      fontSize: 16.0,
    );
  }
}
