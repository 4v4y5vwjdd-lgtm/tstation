import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../enums/user_verify_status.dart';
import '../../l10n/l10n.dart';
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

class VerifyScreen extends StatelessWidget {
  const VerifyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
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
                    CommonSettingTile(title: '认证身份', onTap: ()async{
                      if(!user.kyc){
                        pushScreen(context, IdentityVerifyScreen());
                      }else{
                        context.loaderOverlay.show();
                        try{
                          final model  = await IdentityVerifyModel.getLasterModel();
                          if(!context.mounted)return;
                          context.loaderOverlay.hide();
                          if(model == null)return;
                          pushScreen(context, IdentityVerifyScreen(initialStatus: model.status, model: model,));
                        }catch (e){
                          if(!context.mounted)return;
                          context.loaderOverlay.hide();
                        }

                      }
                      // TODO 认证身份页面
                    },trailingText: user.kyc ? '已认证' : null,),
                    Divider(
                      height: 0,
                      color: AppColor.paragraph,
                    ),
                    CommonSettingTile(title: '设置收款银行户口', onTap: (){
                      // TODO 银行信息界面
                      if(!user.kyc){
                        twoBtnDialog(context: context, title: '无法认证银行信息', msg: '未通过身份验证无法通过', submitText: '去认证', onSubmit: (){
                          pushScreen(context, IdentityVerifyScreen());
                        });
                        return;
                      }
                      if(!user.withdraw_status){
                        pushScreen(context, BankVerifyScreen());
                      }else{

                      }
                    }, trailingText: user.withdraw_status ? '****jfkaj' : null),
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
