import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:humanize_duration/humanize_duration.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:timezone/timezone.dart' as timezone;

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart';

int calculateAge(DateTime birthDate) {
  final now = DateTime.now();
  int age = now.year - birthDate.year;
  if (now.month < birthDate.month || (now.month == birthDate.month && now.day < birthDate.day)) {
    age--;
  }
  return age;
}
String getAgeRangeString(int age, BuildContext context) {
  if (age >= 65) return '65${L10n.of(context)!.age}+';
  int start = (age ~/ 5) * 5;
  int end = start + 4;
  return '$start-$end${L10n.of(context)!.age}';
}

String capitalize(String input) {
  if (input.isEmpty) return input;
  return input[0].toUpperCase() + input.substring(1).toLowerCase();
}

/// See: https://stackoverflow.com/questions/44991968
void closeKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

NumberFormat currency = NumberFormat('#,##0.##', 'en_US');

String priceFormat({
  required num price,
  required SupportedLocale locale,
  required BuildContext context,
}) {
  if (locale == SupportedLocale.en) {
    if (price >= 10000) {
      int k = price ~/ 1000;
      return '${L10n.of(context)!.around}${getCurrencySymbol()}$k${L10n.of(context)!.k}';
    } else {
      return '${getCurrencySymbol()}${currency.format(price)}';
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
    } else {
      return '${dotenv.env['CURRENCY_SYMBOL']}${currency.format(price)}';
    }
  }
}

String? localTimezone(DateTime? time) {
  if (time == null) return null;
  timezone.Location hk = timezone.getLocation(AppLocalization.currentTimeZone ?? 'Asia/Hong Kong');
  timezone.TZDateTime finalTime = timezone.TZDateTime.from(time, hk);
  return DateFormat('yyyy-MM-dd HH:mm:ss').format(finalTime);
}

/// Make it so that the `timeago` package can correctly recognize the current timestamp as a UTC time
DateTime toUtc(String time) {
  return toLocale(time);
}

DateTime? tryToUtc(String? time){
  if(time == null) return null;
  return toLocale(time);
}

DateTime toLocale(String time){
  DateTime dateTime = DateTime.parse(time);
  return dateTime.toLocal();
}

enum TimeFormat {
  standard,
  units,
}

String durationFormat(Duration duration, TimeFormat format) {
  if (format == TimeFormat.standard) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60).abs());
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60).abs());
    return '$twoDigitMinutes:$twoDigitSeconds';
  } else {
    Map<SupportedLocale, HumanizeLanguage> language = {
      SupportedLocale.zhCn: const ZhCnLanguage(),
      SupportedLocale.zhHk: const ZhTwLanguage(),
      SupportedLocale.en: const EnLanguage(),
    };
    return L10n.of(navigatorKey.currentContext!)!.timeLeft(
      humanizeDuration(
        duration,
        language: language[AppLocalization.currentLocale] ?? const EnLanguage(),
        options: HumanizeOptions(
          units: [Units.day, Units.hour, Units.minute, Units.second],
          delimiter: AppLocalization.currentLocale == SupportedLocale.en ? ' ' : '',
          spacer: AppLocalization.currentLocale == SupportedLocale.en ? ' ' : '',
        ),
      ),
    );
  }
}

/// Format errors into map from backend according to field names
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

/// Get locale string from local storage and convert into Locale object
Locale? localeFromLocal(String? lang) {
  if (lang == null) return null;
  if (lang.length > 2) {
    return Locale(lang.substring(0, 2), lang.substring(2, 4));
  } else {
    return Locale(lang);
  }
}

/// 與 deal_hkweb `appintro/{tab?}/{lang?}` 約定一致：`en`、`zh`、`zh-Hant`
String webAppIntroLangCode(Locale locale) {
  if (locale.languageCode == 'en') return 'en';
  if (locale.languageCode == 'zh') {
    if (locale.countryCode == 'HK') return 'zh-Hant';
    return 'zh';
  }
  return 'zh-Hant';
}

/// 將 API 回傳的 `/appintro` 基底 URL 加上語種路徑段（如 `/appintro/zh-Hant`）。
/// [tab] 為 `activate` 等獨立分頁時拼成 `/appintro/activate/zh-Hant`。
String appendAppIntroWebLang(String baseUrl, String langCode, {String? tab}) {
  final u = Uri.parse(baseUrl);
  var path = u.path;
  if (path.endsWith('/')) {
    path = path.substring(0, path.length - 1);
  }
  if (tab != null && tab.isNotEmpty) {
    return u.replace(path: '$path/$tab/$langCode').toString();
  }
  return u.replace(path: '$path/$langCode').toString();
}

String countEstimate(int? count) {
  if (count == null) return '';
  int k = count ~/ 1000;
  if (k < 1) return count.toString();
  if (k >= 1000) {
    int m = count ~/ 1000000;
    return '${m}M';
  }
  return '${k}K';
}

// Used for extending the page height to make sure the floating button don't overlap with the content
bool checkWidgetOverlap(GlobalKey widgetKey, GlobalKey otherKey) {
  RenderBox box1 = widgetKey.currentContext!.findRenderObject() as RenderBox;
  RenderBox box2 = otherKey.currentContext!.findRenderObject() as RenderBox;

  final size1 = box1.size;
  final size2 = box2.size;

  final position1 = box1.localToGlobal(Offset.zero);
  final position2 = box2.localToGlobal(Offset.zero);

  final collide = (position1.dx < position2.dx + size2.width &&
      position1.dx + size1.width > position2.dx &&
      position1.dy < position2.dy + size2.height &&
      position1.dy + size1.height > position2.dy);

  return collide;
}

/// Wait for the bool to become true
Future waitUntil(bool Function() variable, [Duration pollInterval = Duration.zero]) {
  var completer = Completer();
  void check() {
    if (variable()) {
      completer.complete();
    } else {
      Timer(pollInterval, check);
    }
  }

  check();
  return completer.future;
}

String formatPrice(num price){
  final currencySymbol = dotenv.env['CURRENCY_SYMBOL'] ?? '';
  return '${dotenv.env['CURRENCY']}$currencySymbol${currency.format(price)}';
}

// 没有HKD的价格
String formatPrice2({required num price}){
  final currencySymbol = dotenv.env['CURRENCY_SYMBOL'] ?? '';
  return '$currencySymbol${currency.format(price)}';
}


String getCurrencySymbol() => dotenv.env['CURRENCY_SYMBOL']!;

/// 将分钟转化为小时
String formatDuration(BuildContext context, int totalMinutes){
  final l10n = L10n.of(context)!;
  if (totalMinutes < 60) {
    // 小于 60 分钟，直接返回分钟
    return l10n.durationMinutes(totalMinutes);
  } else {
    // 大于等于 60 分钟，转换为小时
    double hours = totalMinutes / 60.0;

    // 如果是整数（如 120min -> 2.0），去掉小数点
    String formattedHour = hours % 1 == 0
        ? hours.toInt().toString()
        : hours.toStringAsFixed(1); // 保留一位小数

    final hoursNum = num.tryParse(formattedHour) ?? 1;
    return l10n.durationHours(hoursNum);
  }
}

PhoneNumber createPhoneNumber({required String isdCode, required String phoneNumber}) {
  // 1. 清理区号（去掉可能存在的 + 号）
  final cleanIsdCode = isdCode.replaceAll('+', '').trim();


  final country = countries.firstWhere(
        (c) => c.dialCode == cleanIsdCode,
    orElse: () => countries.firstWhere((c) => c.dialCode == '1'), // 找不到时默认美国，或者抛出异常
  );

  // 3. 组装并返回 PhoneNumber 对象
  return PhoneNumber(
    countryISOCode: country.code,
    countryCode: '+$cleanIsdCode',
    number: phoneNumber.trim(),
  );
}

String maskPhoneNumber({required String isdCode, required String phoneNumber}) {

  String obsuredPhone = phoneNumber.replaceRange(2, 5, '****');
  return '+$isdCode $obsuredPhone';
}