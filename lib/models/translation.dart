import 'package:flutter/foundation.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../enums/supported_locale.dart';

final Logger _logger = GetIt.instance.get<Logger>();

@immutable
class Translation {
  const Translation(this.fieldName, {required this.en, this.zhHk, this.zhCn});

  static Translation fromFieldName(
    String fieldName,
    Map<String, dynamic> json,
  ) {
    if (json[fieldName]['en'] == null) {
      _logger.f('field \'$fieldName\' does not contains the translation for English.');
    }

    return Translation(
      fieldName,
      en: json[fieldName]?['en'] ?? (kDebugMode ? '[MISSING: $fieldName]' : 'Undefined'),
      zhCn: json[fieldName]['zh'],
      zhHk: json[fieldName]['zh-Hant'],
    );
  }

  /// Field name of which the translation belongs to (from a API response)
  final String fieldName;
  final String en;
  final String? zhCn;
  final String? zhHk;

  /// Gets the translation text by [locale]
  ///
  /// Set [fallbackEn] to `false` to return an empty string when [locale] translation is not available,
  /// otherwise it will return the translation text with English
  String get(SupportedLocale locale, {bool fallbackEn = true}) {
    Map<SupportedLocale, String?> str = {
      SupportedLocale.en: en,
      SupportedLocale.zhCn: zhCn,
      SupportedLocale.zhHk: zhHk,
    };
    return str[locale] ?? (fallbackEn ? en : '');
  }

  Map<String, dynamic> toJson({bool removeNull = true}) {
    return {
      'en': en,
      'zh': zhCn,
      'zh-Hant': zhHk,
    };
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is Translation &&
        other.fieldName == fieldName &&
        other.en == en &&
        other.zhCn == zhCn &&
        other.zhHk == zhHk;
  }

  @override
  int get hashCode => Object.hash(fieldName, en, zhCn, zhHk);

  @override
  String toString() {
    return '$runtimeType (en: $en, zhCn: $zhCn, zhHk: $zhHk)';
  }
}
