import 'dart:ui';

enum SupportedLocale {
  en(Locale('en')),
  zhHk(Locale('zh', 'HK')),
  zhCn(Locale('zh', 'cn'));

  const SupportedLocale(this.locale);

  final Locale locale;

  /// Gets all the locale of supported locales
  static List<Locale> locales() {
    return SupportedLocale.values.map((e) => e.locale).toList();
  }
}
