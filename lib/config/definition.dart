import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl_phone_field/countries.dart' as intl_phone;
import 'package:intl_phone_field/countries.dart';
import '../enums/supported_locale.dart';
import '../services/api.dart';

class AppLocalization {
  static const SupportedLocale defaultLocale = SupportedLocale.zhHk;
  static SupportedLocale? currentLocale;
  static List<Country>? supportedCountries;

  static final intl_phone.Country defaultCountry = intl_phone.countries.where((e) => e.dialCode == '852').first;

  static Future<List<Country>?> getSupportedCountries(BuildContext context) async {
    try {
      List countryCodes = ((await Api().get(
        context: context,
        path: '/api/location/countries',
      ))
              ?.data!['location'])
          .map((e) => e['dialing_code'])
          .toList();
      return intl_phone.countries.where((e) => countryCodes.contains(e.dialCode)).toList();
    } catch (_) {
      return null;
    }
  }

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

  static Map<String, String> countryMap = {
    '852': '1',
    '86': '3',
  };

  static String? currentCountryCode;
}

class AppConnectivity {
  /// URL `host name` of the API server
  static final String appHost =
      dotenv.env['ENV'] == 'production' ? dotenv.env['APP_HOST']! : dotenv.env['APP_DEV_HOST']!;
}
