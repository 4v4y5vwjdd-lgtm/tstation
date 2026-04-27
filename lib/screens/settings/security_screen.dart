import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../enums/user_verify_status.dart';
import '../../l10n/l10n.dart';
import '../../models/bank_verify_model.dart';
import '../../models/identity_verify_model.dart';
import '../../models/user.dart';
import '../../styles/box_decoration.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/common.dart';
import '../../utils/dialog.dart';
import 'info_edit/phone_number_change_screen.dart';
import 'info_edit/pwd_auth_screen.dart';
import 'verify/bank_verify_screen.dart';
import 'verify/identity_verify_screen.dart';
import 'widget/common_setting_tile.dart';

GetIt _getIt = GetIt.instance;

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});
  @override
  State<StatefulWidget> createState() => _SecurityScreenState();
}
class _SecurityScreenState extends State<SecurityScreen>{
  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    bool isPending  = user.kyc == UserVerifyStatus.pending;
    bool isConfirmed = user.kyc == UserVerifyStatus.confirmed;
    bool withdrawPending = user.withdrawStatus == UserVerifyStatus.pending;
    bool withdrawConfirmed = user.withdrawStatus == UserVerifyStatus.confirmed;
    String obsuredPhone = user.phoneNumber.replaceRange(2, 5, '****');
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
          L10n.of(context)!.privacy,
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
                            builder: (context) => const PwdAuthScreen(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.changePw,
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
                            builder: (context) => const PhoneNumberChangeScreen(),
                          ),
                        );
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            L10n.of(context)!.changePhoneNo,
                            style: TextStyle(
                              color: AppColor.title,
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Row(
                            children: [
                              Text(
                                '+${user.phoneCountryCode} $obsuredPhone',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontWeight: FontWeight.w400,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(
                                width: 3,
                              ),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: AppColor.paragraph,
                                size: 16,
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    Divider(
                      height: 0,
                      color: AppColor.paragraph,
                    ),
                    CommonSettingTile(title: L10n.of(context)!.idVerify, onTap: ()async{
                      await _navigateToIdentity(context);
                      //  认证身份页面
                    },trailingText:  isPending ? null : user.kyc.label(context),),
                    Divider(
                      height: 0,
                      color: AppColor.paragraph,
                    ),
                    CommonSettingTile(title:L10n.of(context)!.settingBank, onTap: ()async{
                      //  银行信息界面
                      if(!isConfirmed){
                        twoBtnDialog(context: context, title:L10n.of(context)!.cannotVerifyBank, msg: L10n.of(context)!.cannotVerifyBankTip, submitText: L10n.of(context)!.gotoVerify, onSubmit: ()async{
                          // 关闭弹窗
                          Navigator.of(context).pop();
                          await _navigateToIdentity(context);
                          setState(() {

                          });
                        });
                        return;
                      }
                      if(withdrawPending){
                        context.loaderOverlay.show();
                        try{
                          final model  = await IdentityVerifyModel.getLasterModel();
                          if(!context.mounted)return;
                          context.loaderOverlay.hide();
                          if(model == null)return;
                          pushScreen(context, BankVerifyScreen(accountHolderName: model.idName,));
                        }finally{

                        }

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
                        }catch(e,s){
                          _getIt.get<Logger>().d(e);
                          _getIt.get<Logger>().d(s);
                        }finally{
                          context.loaderOverlay.hide();
                        }
                      }
                      setState(() {});
                    }, trailingText:  withdrawPending ? null : user.withdrawStatus.label(context)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> _navigateToIdentity(BuildContext context)async{
    final User user = _getIt.get<User>();
    bool isPending  = user.kyc == UserVerifyStatus.pending;
    bool isConfirmed = user.kyc == UserVerifyStatus.confirmed;
    if(isPending){
      await pushScreen(context, IdentityVerifyScreen());
    }else{
      // 审核中 或 已认证
      context.loaderOverlay.show();
      try{
        final model  = await IdentityVerifyModel.getLasterModel();
        if(!context.mounted)return;
        context.loaderOverlay.hide();
        if(model == null)return;
        await pushScreen(context, IdentityVerifyScreen(initialStatus: user.kyc, model: model,));
      }catch (e){
        if(!context.mounted)return;
        context.loaderOverlay.hide();
      }
    }
    setState(() {});
  }
}
