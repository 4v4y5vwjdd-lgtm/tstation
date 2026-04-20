import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../enums/page_component.dart';
import '../../enums/user_verify_status.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/bank_verify_model.dart';
import '../../models/identity_verify_model.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/box_decoration.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/common.dart';
import '../../utils/dialog.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../../widgets/screen/web_screen.dart';
import '../../widgets/tag/tag_selection_screen.dart';

import '../user_profile/contribution/contribution_history_screen.dart';
import '../user_profile/deal_record/legal_document_page.dart';
import '../user_profile/transaction_record/withdraw_screen.dart';
import 'info_edit/user_info_screen.dart';
import 'language_screen.dart';
import 'security_screen.dart';
import 'termination_setting_screen.dart';
import 'verify/bank_verify_screen.dart';
import 'verify/identity_verify_screen.dart';
import 'verify_screen.dart';
import 'widget/common_setting_tile.dart';

GetIt _getIt = GetIt.instance;

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final User _user = _getIt.get<User>();
  @override
  Widget build(BuildContext context) {

    final userAgreementTitle =Global.settings['terms_conditions_title'].get(AppLocalization.currentLocale!) ?? '';
    final privacyTitle = Global.settings['privacy_policy_title'].get(AppLocalization.currentLocale!) ??'';

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.setting,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 貢獻值/推廣中心
              if(_user.isLoggedIn)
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
                            final res = await Api().get(path: '/api/user/cvcenter');
                            final url = res!.data!['url'];
                            if(!context.mounted)return;
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => WebScreen(approvalUrl: url, title: L10n.of(context)!.cvCenter,),
                              ),
                            );
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                L10n.of(context)!.cvCenter,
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
                        // 我的贡献值
                        Divider(
                          height: 0,
                          color: AppColor.paragraph,
                        ),
                        CommonSettingTile(title: L10n.of(context)!.myCV, onTap:(){
                          pushScreen(context, ContributionHistoryScreen());
                        }),
                        // 我的余额
                        Divider(
                          height: 0,
                          color: AppColor.paragraph,
                        ),
                        CommonSettingTile(title: L10n.of(context)!.myWallet, onTap:() async {
                          if(_user.kyc == UserVerifyStatus.confirmed &&
                              _user.withdrawStatus == UserVerifyStatus.confirmed){
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                  builder: (context) => WithdrawScreen()
                              ),
                            );
                            return;
                          }else if(_user.kyc != UserVerifyStatus.confirmed){
                            if(_user.kyc == UserVerifyStatus.pending){
                              pushScreen(context, IdentityVerifyScreen());
                              return;
                            }else{
                              context.loaderOverlay.show();
                              try{
                                final model = await IdentityVerifyModel.getLasterModel();
                                if(!context.mounted)return;
                                if(model != null){
                                  pushScreen(context, IdentityVerifyScreen(initialStatus: _user.kyc,model: model,));
                                }
                              }finally{
                                context.loaderOverlay.hide();
                              }
                              return;
                            }
                          }else if(_user.withdrawStatus != UserVerifyStatus.confirmed){
                            if(_user.withdrawStatus == UserVerifyStatus.pending){
                              pushScreen(context, BankVerifyScreen());
                            }else{
                              context.loaderOverlay.show();
                              try{
                                final res = await Future.wait([
                                  BankVerifyModel.getModel(),
                                  IdentityVerifyModel.getLasterModel()
                                ]);
                                final bank = res[0] as BankVerifyModel?;
                                final identity = res[1] as IdentityVerifyModel;
                                if(!context.mounted)return;
                                if(bank != null){
                                  pushScreen(context, BankVerifyScreen(initialModel: bank, accountHolderName: identity.idName,));
                                }
                              }finally{
                                context.loaderOverlay.hide();
                              }
                            }
                          }

                        }),

                      ],
                    )
                ),
              if (_user.isLoggedIn)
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
                          try {
                            setState(() {});
                            if (context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => UserInfoScreen(
                                    // For avatar edit display when it's updated
                                    passedInAvatar: _user.avatarImage!,
                                  ),
                                ),
                              );
                            }
                          } on InternetConnectionException catch (_) {
                            if (context.mounted) {
                              showNoInternetDialog(
                                context: context,
                                // Call initState again -> refresh the page to fetch the data again when connected
                                action: () {
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => const DealAppLayout(index: 4),
                                    ),
                                        (route) => false,
                                  );
                                },
                              );
                            }
                          }
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.personalInformation,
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
                      // CommonSettingTile(title: L10n.of(context)!.verifyNCollection, onTap: (){
                      //   pushScreen(context, VerifyScreen());
                      // },),
                      // Divider(
                      //   height: 0,
                      //   color: AppColor.paragraph,
                      // ),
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
                              builder: (context) => const SecurityScreen(),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.privacy,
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
                              builder: (context) => TagSelectionScreen(
                                canCreate: false,
                                capacity: int.tryParse(Global.settings['tag_capacity']) ?? 10,
                                initialOptions: _user.interest,
                                title: L10n.of(context)!.chooseInterest,
                                description: L10n.of(context)!.maxInterest(10),
                                onSubmitted: (selectedOptions) async {
                                  String interest = selectedOptions.map((e) => jsonEncode(e.text)).toList().toString();
                                  var res = await Api().put(
                                    path: '/api/user',
                                    payload: {
                                      'interest': interest,
                                    },
                                  );
                                  if (!(res?.success ?? false)) {
                                    AppToast.alert(res?.validationErrors()['interest']);
                                  } else {
                                    if (context.mounted) {
                                      await _user.fetchUserData(context);
                                    }
                                    setState(() {});
                                    if (context.mounted) {
                                      AppToast.success(L10n.of(context)!.userProfUpdated);
                                      Navigator.of(context).pop();
                                    }
                                  }
                                },
                              ),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.interest,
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
                    ],
                  ),
                ),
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
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const LanguageScreen(),
                          ),
                        );
                        Future.delayed(const Duration(milliseconds: 100), () {
                          if (mounted) {
                            setState(() {});
                          }
                        });
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.language,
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
                        String? url;
                        final resIntro =
                        await Api().get(path: '/api/user/appintro-url');
                        if (resIntro != null &&
                            resIntro.success &&
                            resIntro.data?['url'] != null) {
                          url = resIntro.data!['url'].toString();
                        }
                        if (url == null || url.isEmpty) {
                          if (context.mounted) {
                            AppToast.warn(L10n.of(context)!.failDisplay);
                          }
                          return;
                        }
                        final approvedUrl = url!;
                        if (!context.mounted) return;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => WebScreen(
                              approvalUrl: approvedUrl,
                              title: L10n.of(context)!.platformGuide,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.platformGuide,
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
                  ],
                ),
              ),
              // 条款与细则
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
                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) => LegalDocumentPage(
                                title: userAgreementTitle,
                                remark: 'Terms and Conditions')));
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            userAgreementTitle,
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
                            builder: (context) => LegalDocumentPage(title: privacyTitle, remark: 'Privacy Policy'),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            privacyTitle,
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
                    // 帳號訊息與管理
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
                            builder: (context) => TerminationSettingScreen(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.accountInfo,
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
                    // 关于接不接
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
                        final res = await Api().get(path: '/api/user/aboutJBJ');
                        final url = res!.data!['url'];
                        if(!context.mounted)return;
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => WebScreen(approvalUrl: url, title: L10n.of(context)!.aboutJBJ,),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.aboutJBJ,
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
                  ],
                ),
              ),
              if (_user.isLoggedIn)
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: roundedBoxWithShadow,
                  child: Column(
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
                          context.loaderOverlay.show();
                          await _user.logout().then((value) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const DealAppLayout(index: 0),
                              ),
                                  (route) => false,
                            );
                            context.loaderOverlay.hide();
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.logout,
                              style: TextStyle(
                                color: AppColor.title,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            Icon(
                              Icons.logout_rounded,
                              color: AppColor.paragraph,
                              size: 16,
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                )
            ],
          ),
        ),
      ),
    );
  }
}
