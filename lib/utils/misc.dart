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

Map<String, dynamic> formatErrorMap(Map<String, dynamic> errors) {
  final formattedMap = <String, dynamic>{};
  errors.forEach((k, v) {
    if (v is List) {
      formattedMap[k] = v.join('; ');
    } else {
      formattedMap[k] = v;
    }
  });
  return formattedMap;
}
