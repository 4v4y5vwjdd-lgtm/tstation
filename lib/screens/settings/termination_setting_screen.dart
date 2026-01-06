import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../enums/page_component.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/box_decoration.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../../widgets/tag/tag_selection_screen.dart';

import '../user_profile/deal_record/legal_document_page.dart';
import 'account_delete_page.dart';
import 'info_edit/user_info_screen.dart';
import 'language_screen.dart';
import 'security_screen.dart';

GetIt _getIt = GetIt.instance;

class TerminationSettingScreen extends StatefulWidget {
  const TerminationSettingScreen({super.key});

  @override
  State<TerminationSettingScreen> createState() => _TerminationSettingScreenState();
}

class _TerminationSettingScreenState extends State<TerminationSettingScreen> {
  final User _user = _getIt.get<User>();
  @override
  Widget build(BuildContext context) {
    /*final terminationTitle = Global.settings['account_termination']
    [PageComponent.title]
        ?.get(AppLocalization.currentLocale!) ??
        '';
    final terminationDetails = Global.settings['account_termination']
    [PageComponent.details]
        ?.get(AppLocalization.currentLocale!) ??
        '';*/
    final terminationTitle =Global.settings['account_termination_title'].get(AppLocalization.currentLocale!) ?? '';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.accountInfo,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              if (_user.isLoggedIn)
              // 注册账号管理
              Container(
                margin: const EdgeInsets.all(8),
                decoration: roundedBoxWithShadow,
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
                      onPressed: () async {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => LegalDocumentPage(title: terminationTitle, remark: 'Account Termination'),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            terminationTitle,
                            style: TextStyle(
                              color: AppColor.title,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColor.paragraph,
                            size: 16,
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
                      onPressed: () async {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => AccountDeletionPage(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                L10n.of(context)!.terminationAccount,
                                style: TextStyle(
                                  color: AppColor.title,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Text(
                                L10n.of(context)!.terminationTip3,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: AppColor.paragraph,
                            size: 16,
                          )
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
