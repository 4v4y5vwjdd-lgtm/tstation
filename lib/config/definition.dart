import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl_phone_field/countries.dart' as intl_phone;

import '../enums/supported_locale.dart';

/// Color scheme of the Application
class AppColor {
  static const Color primary = Color(0xff00affa);
  static const Color secondary = Color.fromARGB(255, 255, 223, 13);

  static const Color hint = Color.fromARGB(255, 100, 100, 100);
  static const Color disabled = Colors.grey;
  static final Color url = Colors.blueAccent.shade700;

  static const Color success = Color(0xFF14A44D);
  static const Color warning = Color(0xFFE4A11B);
  static const Color error = Color(0xFFDC4C64);
  static Color paragraph = Colors.grey.shade600;

  static final MaterialColor theme = MaterialColor(AppColor.primary.value, const <int, Color>{
    50: Color(0xFFE0F5FE),
    100: Color(0xFFB3E7FE),
    200: Color(0xFF80D7FD),
    300: Color(0xFF4DC7FC),
    400: Color(0xFF26BBFB),
    500: AppColor.primary,
    600: Color(0xFF00A8F9),
    700: Color(0xFF009FF9),
    800: Color(0xFF0096F8),
    900: Color(0xFF0086F6),
  });
}

class AppLocalization {
  static const SupportedLocale defaultLocale = SupportedLocale.zhHk;
  static intl_phone.Country defaultCountry = intl_phone.countries.where((e) => e.dialCode == '852').first;
  static List<intl_phone.Country> supportedCountries =
      intl_phone.countries.where((e) => ['852', '86'].contains(e.dialCode)).toList();

  static SupportedLocale currentLocale(BuildContext context) {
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
  static String appHost = dotenv.env['ENV'] == 'production' ? dotenv.env['APP_HOST']! : dotenv.env['APP_DEV_HOST']!;
}
