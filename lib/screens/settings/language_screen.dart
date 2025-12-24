import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/app_language.dart';
import '../../services/local_storage.dart';
import '../../styles/box_decoration.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.language,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: roundedBoxWithShadow,
                /*Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        minimumSize: const Size(0, 0),
                        splashFactory: NoSplash.splashFactory,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        AppToast.success(L10n.of(context)!.langUpdated);
                        DealApp.setLocale(context, const Locale('zh', 'HK'));
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                        });
                        lstorage.write(key: 'lang', value: 'zhHK');
                        Navigator.of(context).pop();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.zhHk,
                            style: TextStyle(
                              color: AppColor.title,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          if (AppLocalization.currentLocale == SupportedLocale.zhHk)
                            Icon(
                              Icons.check,
                              color: AppColor.primary,
                              size: 20,
                            )
                        ],
                      ),
                    ),
                    Divider(
                      height: 0,
                      color: AppColor.paragraph,
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        minimumSize: const Size(0, 0),
                        splashFactory: NoSplash.splashFactory,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        AppToast.success(L10n.of(context)!.langUpdated);
                        DealApp.setLocale(context, const Locale('zh'));
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                        });
                        lstorage.write(key: 'lang', value: 'zh');
                        Navigator.of(context).pop();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.zhCH,
                            style: TextStyle(
                              color: AppColor.title,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          if (AppLocalization.currentLocale == SupportedLocale.zhCn)
                            Icon(
                              Icons.check,
                              color: AppColor.primary,
                              size: 20,
                            )
                        ],
                      ),
                    ),
                    Divider(
                      height: 0,
                      color: AppColor.paragraph,
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        minimumSize: const Size(0, 0),
                        splashFactory: NoSplash.splashFactory,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        AppToast.success(L10n.of(context)!.langUpdated);
                        DealApp.setLocale(context, const Locale('en'));
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                        });
                        lstorage.write(key: 'lang', value: 'en');
                        Navigator.of(context).pop();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.en,
                            style: TextStyle(
                              color: AppColor.title,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          if (AppLocalization.currentLocale == SupportedLocale.en)
                            Icon(
                              Icons.check,
                              color: AppColor.primary,
                              size: 20,
                            )
                        ],
                      ),
                    ),
                  ],

                ),*/
                child:  Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FutureBuilder<List<AppLanguage>>(
                      future: AppLanguage.fetchLanguages(),
                      builder: (context, snapshot) {
                        // 1. 加载中状态
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        // 2. 错误或无数据处理
                        if (!snapshot.hasData || snapshot.data!.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        // 3. 过滤可见语言
                        final visibleLanguages = snapshot.data!
                            .where((lang) => lang.status == 1)
                            .toList();

                        return Column(
                          children: visibleLanguages.asMap().entries.map((entry) {
                            int index = entry.key;
                            var lang = entry.value;

                            // 将后端字符串转为 Locale 对象
                            Locale? locale = localeFromLocal(lang.locale);
                            if (locale == null) return const SizedBox.shrink();

                            // 判断当前是否选中
                            // 这里判断逻辑需与你 AppLocalization 中的 SupportedLocale 定义一致
                            final support = SupportedLocale.values.firstWhere((l)=>l.locale == locale);
                            bool isSelected = support == AppLocalization.currentLocale;

                            return Column(
                              children: [
                                // 动态添加分割线：第一项上方不加，后续每一项上方加一条线
                                if (index > 0)
                                  Divider(
                                    height: 0,
                                    color: AppColor.paragraph,
                                  ),

                                TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 0),
                                    splashFactory: NoSplash.splashFactory,
                                    foregroundColor: Colors.white,
                                  ),
                                  onPressed: () {
                                    // 提示并设置语言
                                    AppToast.success(L10n.of(context)!.langUpdated);
                                    DealApp.setLocale(context, locale);

                                    // 状态同步
                                    WidgetsBinding.instance.addPostFrameCallback((_) {
                                      AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                                    });

                                    // 持久化存储
                                    lstorage.write(key: 'lang', value: lang.locale);

                                    // 关闭当前弹窗/页面
                                    Navigator.of(context).pop();

                                    // 如果需要彻底刷新页面栈，可以取消上面那行注释掉下面这行
                                    /*
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (context) => const DealAppLayout(index: 0)),
                      (route) => false,
                    );
                    */
                                  },
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        lang.name, // 动态显示后端配置的名称
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                      if (isSelected)
                                        Icon(
                                          Icons.check,
                                          color: AppColor.primary,
                                          size: 20,
                                        )
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
