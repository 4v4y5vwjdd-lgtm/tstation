import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../services/api.dart';
final _logger = GetIt.instance.get<Logger>();
class AppLanguage {
  final String locale;      //  'zh_HK', 'zh_CN', 'en'
  final String name;      // 显示名称
  final int status;       // 0 = 隐藏, 1 = 可见
  final int isDefault;    // 1 = 默认语言

  AppLanguage({required this.locale, required this.name, required this.status, required this.isDefault});

  bool get isVisible => status == 1;
  bool get isDefaultLang => isDefault == 1;


  static Future<List<AppLanguage>> fetchLanguages() async{
    final res = await Api().get(path: 'api/languages');
    if(res?.success ?? false){
      return [for (var language in res!.data!['languages']) AppLanguage.fromJson(language)];
    }
    return [];
  }


  static AppLanguage fromJson(Map<String, dynamic> json){
    return AppLanguage(
        locale: _parseLocale(json['locale']),
        name: json['name'],
        status: json['status'],
        isDefault: json['is_default']);
  }

  static String _parseLocale(String locale){
    if(locale == 'zh-Hant')return 'zhHK';
    return locale;
  }
}

