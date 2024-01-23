import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../services/local_storage.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/toast.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
    return Scaffold(
      appBar: AppBar(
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
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color.fromRGBO(255, 255, 255, 1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.18),
                      spreadRadius: 1,
                      blurRadius: 2,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: Column(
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
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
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
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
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
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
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
