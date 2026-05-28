import 'package:flutter/cupertino.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../enums/user_verify_status.dart';
import '../l10n/l10n.dart';
import '../models/identity_verify_model.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/settings/verify/identity_verify_screen.dart';
import '../widgets/composes/dialog/membership_fee_dialog.dart';
import 'common.dart';
import 'dialog.dart';

class SecurityGuard {
  static Future<T?> push<T>(BuildContext context, Route<T> route) async{
    final user = getIt.get<User>();
    final bool isVerified =  user.kyc == UserVerifyStatus.confirmed;
    final bool isMembership = user.isMembership;

    if(!isVerified){
      twoBtnDialog(context: context, title:L10n.of(context)!.idVerify, msg: L10n.of(context)!.verifyTip, submitText: L10n.of(context)!.gotoVerify, onSubmit: ()async{
        // 关闭弹窗
        Navigator.of(context).pop();
        await _navigateToIdentity(context);
      });
      return Future.value(null);
    }
    if(!isMembership){
      MembershipFeeDialog.show(context);
      return Future.value(null);
    }
    return Navigator.push(context, route);
  }
  static Future<void> _navigateToIdentity(BuildContext context)async{
    final User user = getIt.get<User>();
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
  }
}