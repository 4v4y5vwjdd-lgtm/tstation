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

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});
  @override
  State<StatefulWidget> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen>{
  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    bool isPending  = user.kyc == UserVerifyStatus.pending;
    bool isConfirmed = user.kyc == UserVerifyStatus.confirmed;
    bool withdrawPending = user.withdrawStatus == UserVerifyStatus.pending;
    bool withdrawConfirmed = user.withdrawStatus == UserVerifyStatus.confirmed;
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
                    CommonSettingTile(title: L10n.of(context)!.idVerify, onTap: ()async{
                      await _navigateToIdentity(context);
                      // TODO 认证身份页面
                    },trailingText:  isPending ? null : user.kyc.label(context),),
                    Divider(
                      height: 0,
                      color: AppColor.paragraph,
                    ),
                    CommonSettingTile(title:L10n.of(context)!.settingBank, onTap: ()async{
                      // TODO 银行信息界面
                      if(!isConfirmed){
                        twoBtnDialog(context: context, title:L10n.of(context)!.cannotVerifyBank, msg: L10n.of(context)!.cannotVerifyBankTip, submitText: L10n.of(context)!.gotoVerify, onSubmit: ()async{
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
