import '../enums/supported_locale.dart';

class Description {
  Description({required this.en, this.zhHk, this.zhCn});

  Description.fromJson(Map<String, dynamic> json) {
    en = json['en'] ??
        (throw const FormatException(
            'Key \'en\' does not exists in the json or it contains a Null value.'));
    zhCn = json['zh'];
    zhHk = json['zh-Hant']; // TODO: update datebase column to 'zh_hk'
  }

  late final String en;
  late final String? zhCn;
  late final String? zhHk;

  String text(SupportedLocale locale, {bool canFallback = true}) {
    switch (locale) {
      case SupportedLocale.en:
        return en;
      case SupportedLocale.zhCn:
        return zhCn ?? (canFallback ? en : '');
      case SupportedLocale.zhHk:
        return zhHk ?? (canFallback ? en : '');
    }
  }

  @override
  String toString() {
    return {'en': en, 'zhCn': zhCn, 'zhHk': zhHk}.toString();
  }
}
