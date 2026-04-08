import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../enums/user_verify_status.dart';
import '../l10n/l10n.dart';
import '../models/identity_verify_model.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/settings/verify/identity_verify_screen.dart';
import 'common.dart';
import 'compliance_dialog.dart';
import 'dialog.dart';

mixin ActionGuardMixin {
  /// --- 核心引擎：处理所有拦截与加载逻辑 (内部调用) ---
  Future<void> _performGuard(
      BuildContext context, {
        required Future<void> Function() onPassed,
        bool requireLogin = true,
        bool requireKyc = false,
        bool requireActive = false,
        bool checkCanPost = false,
        bool checkCanApply = false,
        bool showCompliance = false, // 是否需要显示合规弹窗
        String? errorTitle,
        String? errorMsg,
      }) async {
    final user = getIt.get<User>();



    try {

      //  登录检查
      if (requireLogin && !user.isLoggedIn) {
        context.loaderOverlay.hide();
        await pushScreen(context, const AuthenticationScreen());
        return;
      }

      context.loaderOverlay.show();
      // 同步最新用户信息
      await user.updateUserStatus();
      if (!context.mounted) return;


      // 基础活跃检查
      if (requireActive && !user.active) {
        context.loaderOverlay.hide();
        genericDialog(
          context: context,
          title: errorTitle ?? L10n.of(context)!.cannotCreate,
          msg: errorMsg ?? L10n.of(context)!.inactiveUser,
        );
        return;
      }

      // KYC 检查
      if (requireKyc && user.kyc != UserVerifyStatus.confirmed) {
        context.loaderOverlay.hide();
        _showKycInterruptDialog(context, user);
        return;
      }


      // 发布权限检查
      if (checkCanPost && !user.canPost) {
        context.loaderOverlay.hide();
        genericDialog(
          context: context,
          title: L10n.of(context)!.cantPostTitle,
          msg: L10n.of(context)!.cantPostTip,
        );
        return;
      }

      // 申请权限检查
      if (checkCanApply && !user.canApply) {
        context.loaderOverlay.hide();
        genericDialog(
          context: context,
          title: L10n.of(context)!.cantApplyTitle,
          msg: L10n.of(context)!.cantApplyTip,
        );
        return;
      }

      // --- 所有检查通过 ---
      context.loaderOverlay.hide();

      if (showCompliance) {
        // 如果需要合规确认
        ComplianceDialog.show(context, onConfirm: () async {
          context.loaderOverlay.show();
          try{
            await onPassed();
          }finally{
            if(context.mounted) context.loaderOverlay.hide();
          }

        });
      } else {
        context.loaderOverlay.show();
        try{
          await onPassed();
        }finally{
          if(context.mounted) context.loaderOverlay.hide();
        }
      }
    } catch (e, s) {
      if(context.mounted) context.loaderOverlay.hide();
      getIt.get<Logger>().e(e, stackTrace: s);
    }
  }



  /// 发布类操作 (买时间、卖盲盒等)
  Future<void> guardPost(BuildContext context, Future<void> Function() action) {
    return _performGuard(
      context,
      onPassed: action,
      requireLogin: true,
      requireKyc: true,
      requireActive: true,
      checkCanPost: true,
      showCompliance: true, // 发布通常需要合规确认
    );
  }

  /// 申请类操作 (接单、申请等)
  Future<void> guardApply(BuildContext context, Future<void> Function() action) {
    return _performGuard(
      context,
      onPassed: action,
      requireLogin: true,
      requireKyc: true,
      checkCanApply: true,
      showCompliance: false,
      errorTitle: L10n.of(context)!.cannotApply2,
    );
  }

  /// 基础跳转 (仅需登录)
  Future<void> guardBasic(BuildContext context, Future<void> Function() action) {
    return _performGuard(
      context,
      onPassed: action,
      requireLogin: true,
    );
  }

  // --- 内部辅助跳转方法 ---

  void _showKycInterruptDialog(BuildContext context, User user) {
    twoBtnDialog(
      context: context,
      title: L10n.of(context)!.idVerify,
      msg: L10n.of(context)!.verifyTip,
      submitText: L10n.of(context)!.gotoVerify,
      onSubmit: () async {
        await _navigateToIdentity(context);
      },
    );
  }

  Future<void> _navigateToIdentity(BuildContext context) async {
    final User user = getIt.get<User>();

    if (user.kyc == UserVerifyStatus.pending) {
      await pushScreen(context, IdentityVerifyScreen());
      return;
    }


    context.loaderOverlay.show();
    try {
      final model = await IdentityVerifyModel.getLasterModel();
      if (!context.mounted) return;
      context.loaderOverlay.hide();

      if (model == null) return;
      await pushScreen(context, IdentityVerifyScreen(
        initialStatus: user.kyc,
        model: model,
      ));
    } catch (e) {
      if (!context.mounted) return;
      context.loaderOverlay.hide();
    }
  }
}