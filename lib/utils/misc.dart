import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:humanize_duration/humanize_duration.dart';
import 'package:intl/intl.dart';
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
      return '${L10n.of(context)!.around}\$$k${L10n.of(context)!.k}';
    } else {
      return '\$${currency.format(price)}';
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
  // DateTime dateTime = DateTime.parse(time);
  //
  // DateTime utcDateTime = DateTime.utc(
  //   dateTime.year,
  //   dateTime.month,
  //   dateTime.day,
  //   dateTime.hour,
  //   dateTime.minute,
  //   dateTime.second,
  // );
  // return utcDateTime;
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

  final doubleValue = price.toDouble();
  if (doubleValue == doubleValue.toInt()) {
    // 是整数，不显示小数部分
    return '${dotenv.env['CURRENCY']}$currencySymbol${doubleValue.toInt()}';
  } else {
    // 有小数，强制保留两位
    return '${dotenv.env['CURRENCY']}$currencySymbol${doubleValue.toStringAsFixed(2)}';
  }
}

// 没有HKD的价格
String formatPrice2({required num price}){
  final currencySymbol = dotenv.env['CURRENCY_SYMBOL'] ?? '';

  final doubleValue = price.toDouble();
  if (doubleValue == doubleValue.toInt()) {
    // 是整数，不显示小数部分
    return '$currencySymbol${doubleValue.toInt()}';
  } else {
    // 有小数，强制保留两位
    return '$currencySymbol${doubleValue.toStringAsFixed(2)}';
  }
}