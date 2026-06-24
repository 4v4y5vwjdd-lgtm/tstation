import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl_phone_field/countries.dart' as intl_phone;
import 'package:intl_phone_field/countries.dart';

import '../enums/supported_locale.dart';
import '../main.dart';
import '../models/notice_model.dart';
import '../models/unread_counts.dart';

class AppLocalization {
  static SupportedLocale defaultLocale = SupportedLocale.zhHk;
  static SupportedLocale? currentLocale;

  // TODO: remove redundant / unneccessary variables

  static List<Country>? supportedCountries;
  static List<dynamic>? countries;

  static final intl_phone.Country defaultCountry = intl_phone.countries.where((e) => e.dialCode == '852').first;

  static String? currentTimeZone;

  /// To get the new locale when user select a new language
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

  /// User's selected location
  static Map<String, dynamic>? locationMap;

  static String? currentCountryCode;

  /// Variable for `intl_phone` to get the correct language
  static String currentLanguageCode = AppLocalization.languageCode[Localizations.localeOf(navigatorKey.currentContext!).toString()]!;
}

class AppConnectivity {
  /// URL `host name` of the API server
  static final String appHost = dotenv.env['ENV'] == 'production' ? dotenv.env['APP_HOST']! : dotenv.env['APP_DEV_HOST']!;
  static String? shareUrl;
}

/// Ordinary deal (task) price ceiling in HKD (client-side validation only).
class DealPriceLimits {
  DealPriceLimits._();

  static const double maxHkd = 1000000;

  /// Human-readable; update if `maxHkd` changes.
  static const String maxHkdDisplay = '1,000,000';
}

class Global {
  /// Static variables
  static Map<dynamic, dynamic> settings = {};
  static int globalSeed = DateTime.now().millisecondsSinceEpoch;
  static int globalDealSeed = DateTime.now().millisecondsSinceEpoch;
  static int globalIdleProductSeed = DateTime.now().millisecondsSinceEpoch;

  /// Temp variables
  static int? lastIndex;
  static DateTime? dealUpdateTime;
  static int? notificationCount;
  static bool initialized = false;
  static bool entryDialogShown = false; // 弹窗显示
  static ValueNotifier<UnreadCounts> unreadCountsNotifier = ValueNotifier(UnreadCounts());
  static void updateCounts(UnreadCounts newCounts) {
    unreadCountsNotifier.value = newCounts;
  }
  // 版本升级
  static bool needsUpdate = false;      // 是否有  新版本
  static bool isForceUpdate = false;    // 是否是强制更新

  // TODO update this to a callback from the `User.fetchCancellationHistory` function instead of global variable
  static final List<int> cancellationCount = [0, 0, 0];
}

/// [app_settings] `interest_tag_can_create`：1/true=设置页「兴趣类别」可新建标签，0/false=仅可选已有标签；未下发时默认关闭。
bool isInterestTagCreateEnabled() {
  final raw = Global.settings['interest_tag_can_create'];
  if (raw == null) return false;
  final s = raw.toString().trim().toLowerCase();
  if (s == '0' || s == 'false') return false;
  if (s == '1' || s == 'true') return true;
  return false;
}

/// [app_settings] `order_tag_can_create`：1/true=发布订单时可新建标签，0/false=仅可选已有标签；未下发时默认允许。
bool isOrderTagCreateEnabled() {
  final raw = Global.settings['order_tag_can_create'];
  if (raw == null) return true;
  final s = raw.toString().trim().toLowerCase();
  if (s == '0' || s == 'false') return false;
  if (s == '1' || s == 'true') return true;
  return true;
}



class JBJSettings{
  static bool get displayOrderDate => Global.settings['display_order_date'] == '1' || Global.settings['display_order_date'] == 1;
}
