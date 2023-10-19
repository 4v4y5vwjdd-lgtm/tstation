import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

/// Displays a toast with [message] at the [position] of the screen with the durating [length].
///
/// Style: grey brackground and white text
void info(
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
    backgroundColor: Colors.black45,
    fontSize: 18.0,
  );
}

/// Displays a toast with [message] at the [position] of the screen with the durating [length].
///
/// Style: yellow brackground and white text
void warn(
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
    backgroundColor: const Color.fromARGB(255, 225, 190, 0),
    fontSize: 16.0,
  );
}

/// Displays a toast with [message] at the [position] of the screen with the durating [length].
///
/// Style: red brackground and white text
void alert(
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
    backgroundColor: const Color.fromARGB(255, 180, 20, 0),
    fontSize: 16.0,
  );
}

/// Displays a toast with [message] at the [position] of the screen with the durating [length].
///
/// Style: green brackground and white text
void success(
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
    backgroundColor: const Color(0xff28a745),
    fontSize: 16.0,
  );
}
