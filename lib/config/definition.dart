import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl_phone_field/countries.dart' as intl_phone;

import '../enums/supported_locale.dart';

class AppLocalization {
  static const SupportedLocale defaultLocale = SupportedLocale.zhHk;
  static SupportedLocale? currentLocale;

  static final intl_phone.Country defaultCountry = intl_phone.countries.where((e) => e.dialCode == '852').first;

  static final List<intl_phone.Country> supportedCountries =
      intl_phone.countries.where((e) => ['852', '86'].contains(e.dialCode)).toList();

  static SupportedLocale getCurrentLocale(BuildContext context) {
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
}

class AppConnectivity {
  /// URL `host name` of the API server
  static final String appHost =
      dotenv.env['ENV'] == 'production' ? dotenv.env['APP_HOST']! : dotenv.env['APP_DEV_HOST']!;
}
