import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as timezone;

void closeKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

String getCurrentTimezone(DateTime time) {
  timezone.Location hk = timezone.getLocation('Asia/Hong_Kong');
  timezone.TZDateTime finalTime = timezone.TZDateTime.from(time, hk);
  return DateFormat('yyyy-MM-dd HH:mm:ss').format(finalTime);
}

DateTime convertTime(DateTime time) {
  final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
  final String formattedTime = formatter.format(time);
  return formatter.parse(formattedTime);
}
