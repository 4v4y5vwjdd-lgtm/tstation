import 'package:flutter/material.dart';

import '../enums/supported_locale.dart';

void closeKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

SupportedLocale currentLocale(BuildContext context) {
  switch (Localizations.localeOf(context).toString()) {
    case 'en':
      return SupportedLocale.en;
    case 'zh':
      return SupportedLocale.zhCn;
    case 'zh_HK':
      return SupportedLocale.zhHk;
    default:
      return SupportedLocale.en;
  }
}
