import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as timezone;

import '../l10n/l10n.dart';

void closeKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

String priceEstimate(num price, BuildContext context) {
  if (Localizations.localeOf(context).toString() == 'en') {
    int k = price ~/ 1000;
    if (k >= 1) {
      return '${L10n.of(context)!.around}$k${L10n.of(context)!.thousand}';
    } else {
      return '\$$price';
    }
  } else {
    int k = price % 10000 ~/ 1000;
    int tenK = price ~/ 10000;
    if (tenK >= 1) {
      if (k >= 1) {
        return '${L10n.of(context)!.around}$tenK${L10n.of(context)!.tenThou}$k${L10n.of(context)!.thousand}';
      } else {
        return '${L10n.of(context)!.around}$tenK${L10n.of(context)!.tenThou}';
      }
    } else if (k >= 1) {
      return '${L10n.of(context)!.around}$k${L10n.of(context)!.thousand}';
    } else {
      return '\$$price';
    }
  }
}

String? getCurrentTimezone(DateTime? time) {
  if (time == null) return null;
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
