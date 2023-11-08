import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as timezone;

import '../l10n/l10n.dart';

void closeKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

String priceEstimate({
  required num price,
  required String locale,
  required BuildContext context,
}) {
  if (locale == 'en') {
    if (price >= 1000) {
      int k = price ~/ 1000;
      return '${L10n.of(context)!.around}$k${L10n.of(context)!.k}';
    } else {
      return '\$$price';
    }
  } else {
    if (price >= 10000) {
      int tenK = price ~/ 10000;
      int k = (price % 10000) ~/ 1000;
      if (k >= 1) {
        return '${L10n.of(context)!.around}$tenK${L10n.of(context)!.tenK}$k${L10n.of(context)!.k}';
      } else {
        return '${L10n.of(context)!.around}$tenK${L10n.of(context)!.tenK}';
      }
    } else if (price >= 1000) {
      int k = price ~/ 1000;
      return '${L10n.of(context)!.around}$k${L10n.of(context)!.k}';
    } else {
      return '\$$price';
    }
  }
}

String? localTimezone(DateTime? time) {
  if (time == null) return null;
  timezone.Location hk = timezone.getLocation('Asia/Hong_Kong');
  timezone.TZDateTime finalTime = timezone.TZDateTime.from(time, hk);
  return DateFormat('yyyy-MM-dd HH:mm:ss').format(finalTime);
}

/// Make it so that the timeago package can correctly recognize the current timestamp as a UTC time
DateTime toUtc(String time) {
  DateTime dateTime = DateTime.parse(time);

  DateTime utcDateTime = DateTime.utc(
    dateTime.year,
    dateTime.month,
    dateTime.day,
    dateTime.hour,
    dateTime.minute,
    dateTime.second,
  );
  return utcDateTime;
}

Map<String, dynamic> formatErrorMap(Map<String, dynamic>? errors) {
  if (errors == null) return {};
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

Locale? localeFromLocal(String? lang) {
  if (lang == null) return null;
  if (lang.length > 2) {
    return Locale(lang.substring(0, 2), lang.substring(2, 4));
  } else {
    return Locale(lang);
  }
}
