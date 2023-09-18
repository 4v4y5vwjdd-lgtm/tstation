import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

String priceEstimate(num price, BuildContext context) {
  final word = L10n.of(context);
  if (Localizations.localeOf(context).toString() == 'en') {
    int k = price ~/ 1000;
    if (k >= 1) {
      return '${word!.around}$k${word.thousand}';
    } else {
      return '\$$price';
    }
  } else {
    int k = price % 10000 ~/ 1000;
    int tenK = price ~/ 10000;
    if (tenK >= 1) {
      if (k >= 1) {
        return '${word!.around}$tenK${word.tenThou}$k${word.thousand}';
      } else {
        return '${word!.around}$tenK${word.tenThou}';
      }
    } else if (k >= 1) {
      return '${word!.around}$k${word.thousand}';
    } else {
      return '\$$price';
    }
  }
}
