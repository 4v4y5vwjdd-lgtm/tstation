import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl_phone_field/countries.dart' as intl_phone;
import 'package:intl_phone_field/countries.dart';
import '../enums/page_component.dart';
import '../enums/supported_locale.dart';
import '../main.dart';
import '../models/translation.dart';
import '../services/api.dart';

class AppLocalization {
  static SupportedLocale defaultLocale = SupportedLocale.zhHk;
  static SupportedLocale? currentLocale;
  static List<Country>? supportedCountries;

  static final intl_phone.Country defaultCountry = intl_phone.countries.where((e) => e.dialCode == '852').first;

  static Future<List<Country>?> getSupportedCountries(BuildContext context) async {
    try {
      AppLocalization.countries = (await Api().get(
        path: '/api/location/countries',
      ))
          ?.data!['location'];
      countryMap = {
        for (var country in AppLocalization.countries!) country['dialing_code'].toString(): country['code'].toString()
      };
      List countryCodes = countries!.map((e) => e['dialing_code']).toList();
      return intl_phone.countries.where((e) => countryCodes.contains(e.dialCode)).toList();
    } catch (_) {
      return null;
    }
  }

  static SupportedLocale getCurrentLocale(BuildContext context) {
    Map<String, SupportedLocale> locale = {
      'en': SupportedLocale.en,
      'zh': SupportedLocale.zhCn,
      'zh_HK': SupportedLocale.zhHk,
    };
    return locale[Localizations.localeOf(context).toString()]!;
  }

  static Map<String, String> languageCode = {
    'en': 'en',
    'zh': 'zh',
    'zh_HK': 'yue',
  };
  static Map<String, String>? countryMap;

  static String? currentCountryCode;
  static List? countries;
  static String currentLanguageCode =
      AppLocalization.languageCode[Localizations.localeOf(navigatorKey.currentContext!).toString()]!;
}

class AppConnectivity {
  /// URL `host name` of the API server
  static final String appHost =
      dotenv.env['ENV'] == 'production' ? dotenv.env['APP_HOST']! : dotenv.env['APP_DEV_HOST']!;
  static String? shareUrl;
}

// TODO: refactor global variables
class Global {
  /// Static variables
  static String? captchaImagePath;
  static String? logoImagePath;
  static bool? mapSearchActive;
  static int? dealCapacity;
  static int? tagCapacity;
  static int? finishTime;
  static int? autoCompleteTime;
  static int? autoNotCompleteTime;
  static TextTheme? customTextTheme;
  static String? commissionPercentage;
  static Map<PageComponent, Translation> paymentPage = {};

  /// Temp variables
  static int? lastIndex;
  static DateTime? dealUpdateTime;
}
