import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl_phone_field/countries.dart' as intl_phone;
import 'package:intl_phone_field/countries.dart';
import 'package:timeago/timeago.dart';

import '../enums/supported_locale.dart';
import '../services/api.dart';

class AppLocalization {
  static const SupportedLocale defaultLocale = SupportedLocale.zhHk;
  static SupportedLocale? currentLocale;

  static final intl_phone.Country defaultCountry = intl_phone.countries.where((e) => e.dialCode == '852').first;

  static Future<List<Country>> getSupportedCountries() async {
    List countryCodes =
        ((await Api().get(path: '/api/location/countries')).data!['location']).map((e) => e['dialing_code']).toList();
    return intl_phone.countries.where((e) => countryCodes.contains(e.dialCode)).toList();
  }

  static List<Country>? supportedCountries;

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

/// Custom localization for timeago package
/// Removed '約' and unnecessary separator spaces
/// Month and Years are unused
class CustomZhMessages implements LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '前';
  @override
  String suffixFromNow() => '後';
  @override
  String lessThanOneMinute(int seconds) => '$seconds秒';
  @override
  String aboutAMinute(int minutes) => '1分鐘';
  @override
  String minutes(int minutes) => '$minutes分鐘';
  @override
  String aboutAnHour(int minutes) => '1小時';
  @override
  String hours(int hours) => '$hours小時';
  @override
  String aDay(int hours) => '1天';
  @override
  String days(int days) => '$days日';
  @override
  String aboutAMonth(int days) => '1個月';
  @override
  String months(int months) => '$months個月';
  @override
  String aboutAYear(int year) => '1年';
  @override
  String years(int years) => '$years年';
  @override
  String wordSeparator() => '';
}

class AppConnectivity {
  /// URL `host name` of the API server
  static final String appHost =
      dotenv.env['ENV'] == 'production' ? dotenv.env['APP_HOST']! : dotenv.env['APP_DEV_HOST']!;
}
