import 'l10n.dart';

/// The translations for Chinese (`zh`).
class L10nZh extends L10n {
  L10nZh([String locale = 'zh']) : super(locale);

  @override
  String get homePage => '主頁';
}

/// The translations for Chinese, as used in Hong Kong (`zh_HK`).
class L10nZhHk extends L10nZh {
  L10nZhHk(): super('zh_HK');

  @override
  String get homePage => '主頁';
}
