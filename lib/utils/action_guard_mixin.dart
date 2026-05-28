import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../enums/user_verify_status.dart';
import '../l10n/l10n.dart';
import '../models/identity_verify_model.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/settings/verify/identity_verify_screen.dart';
import '../widgets/composes/dialog/membership_fee_dialog.dart';
import 'common.dart';
import 'compliance_dialog.dart';
import 'dialog.dart';
import 'order_route_helper.dart';

// --- 内部辅助：KYC 未完成时弹窗引导 ---

void _actionGuardShowKycInterrupt(BuildContext context, User user) {
  twoBtnDialog(
    context: context,
    title: L10n.of(context)!.idVerify,
    msg: L10n.of(context)!.verifyTip,
    submitText: L10n.of(context)!.gotoVerify,
    onSubmit: () async {
      Navigator.of(context).pop();
      await _actionGuardNavigateToIdentity(context);
    },
  );
}

Future<void> _actionGuardNavigateToIdentity(BuildContext context) async {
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
    await pushScreen(
      context,
      IdentityVerifyScreen(
        initialStatus: user.kyc,
        model: model,
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    context.loaderOverlay.hide();
  }
}

/// --- 核心引擎：处理所有拦截与加载逻辑（[ActionGuardMixin] 与 [runGuardedPost]/[runGuardedApply] 共用）---
///
/// [showCompliance] 为 true 时，会先通过前述校验，再弹出合规确认；确认后再执行 [onPassed]。
Future<void> actionGuardPerform(
    BuildContext context, {
      required Future<void> Function() onPassed,
      bool requireLogin = true,
      bool requireKyc = false,
      bool requireActive = false,
      bool checkCanPost = false,
      bool checkCanApply = false,
      bool checkMembership = false,
      bool showCompliance = false,
      bool checkIsMember = false,
      String? errorTitle,
      String? errorMsg,
    }) async {
  final user = getIt.get<User>();

  try {
    // 登录检查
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
    if(checkIsMember && !user.hasMembership && user.isLoggedIn){
      context.loaderOverlay.hide();
      OrderRouteHelper.navigateToTimeTradingRegistration(context);
      return;
    }
    // KYC 检查
    if (requireKyc && user.kyc != UserVerifyStatus.confirmed) {
      context.loaderOverlay.hide();
      _actionGuardShowKycInterrupt(context, user);
      return;
    }

    // 发布权限检查
    if (checkCanPost && !user.canPost) {
      context.loaderOverlay.hide();
      genericDialog(
        context: context,
        title: L10n.of(context)!.cantPostTitle,
        msg: L10n.of(context)!.postTip2,
      );
      return;
    }

    // 申请权限检查
    if (checkCanApply && !user.canApply) {
      context.loaderOverlay.hide();
      genericDialog(
        context: context,
        title: L10n.of(context)!.cantApplyTitle,
        msg: L10n.of(context)!.postTip2,
      );
      return;
    }



    if(checkMembership && !user.isMembership){
      //  提示窗语句
      context.loaderOverlay.hide();
      MembershipFeeDialog.show(context);
      return;
    }

    // --- 所有检查通过 ---
    context.loaderOverlay.hide();

    // 如果需要合规确认
    if (showCompliance) {
      ComplianceDialog.show(context, onConfirm: () async {
        await onPassed();
      });
    } else {
      await onPassed();
    }
  } catch (e, s) {
    if (context.mounted) context.loaderOverlay.hide();
    getIt.get<Logger>().e(e, stackTrace: s);
  }
}

/// 发布类操作（买时间、卖盲盒等）；与 [ActionGuardMixin.guardPost] 规则一致。
Future<void> runGuardedPost(BuildContext context, Future<void> Function() onPassed) {
  return actionGuardPerform(
    context,
    onPassed: onPassed,
    requireLogin: true,
    requireKyc: true,
    requireActive: true,
    checkCanPost: true,
    checkCanApply: false,
    showCompliance: true,
    checkMembership: true,
    checkIsMember: true,
    errorTitle: L10n.of(context)!.cantPostTitle,
  );
}

/// 申请类操作（接单、申请等）；与 [ActionGuardMixin.guardApply] 规则一致。
Future<void> runGuardedApply(BuildContext context, Future<void> Function() onPassed) {
  return actionGuardPerform(
    context,
    onPassed: onPassed,
    requireLogin: true,
    requireKyc: true,
    requireActive: false,
    checkCanPost: false,
    checkCanApply: true,
    showCompliance: false,
    checkMembership: true,
    checkIsMember: true,
    errorTitle: L10n.of(context)!.cannotApply2,
  );
}

mixin ActionGuardMixin {
  /// --- 内部调用：转给 [actionGuardPerform] ---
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
      }) {
    return actionGuardPerform(
      context,
      onPassed: onPassed,
      requireLogin: requireLogin,
      requireKyc: requireKyc,
      requireActive: requireActive,
      checkCanPost: checkCanPost,
      checkCanApply: checkCanApply,
      showCompliance: showCompliance,
      errorTitle: errorTitle,
      errorMsg: errorMsg,
    );
  }

  /// 发布类操作（买时间、卖盲盒等）
  Future<void> guardPost(BuildContext context, Future<void> Function() action) {
    return runGuardedPost(context, action);
  }

  /// 申请类操作（接单、申请等）
  Future<void> guardApply(BuildContext context, Future<void> Function() action) {
    return runGuardedApply(context, action);
  }

  /// 基础跳转（仅需登录）
  Future<void> guardBasic(BuildContext context, Future<void> Function() action) {
    return actionGuardPerform(
      context,
      onPassed: action,
      requireLogin: true,
    );
  }
}
