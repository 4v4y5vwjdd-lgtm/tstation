import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';

enum UserVerifyStatus {
  pending,           // 草稿填写中（初始 / 重新填写）
  pendingConfirm,   // 用户已填完，等待确认
  verify,           // 用户确认后，等待管理员审核
  reverify,
  confirmed,        // 审核通过
  rejected,        // 审核拒绝
  unknown
}

extension VerifyStatusX on UserVerifyStatus {
  bool get canEdit =>
      this == UserVerifyStatus.pending ||
          this == UserVerifyStatus.rejected ||
          this == UserVerifyStatus.confirmed; // 通过后也可重新提交

  bool get isReadOnly => this == UserVerifyStatus.verify;

  bool get isPendingConfirm => this == UserVerifyStatus.pendingConfirm;

  static UserVerifyStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return UserVerifyStatus.pending;
      case 'verify':
        return UserVerifyStatus.verify;
      case 'confirmed':
        return UserVerifyStatus.confirmed;
      case 'rejected':
        return UserVerifyStatus.rejected;
      case 'reverify':
        return UserVerifyStatus.reverify;
      default:
        return UserVerifyStatus.unknown;
    }
  }
  String? label(BuildContext context) {
    switch (this) {
      case UserVerifyStatus.pending:
        return null;
      case UserVerifyStatus.pendingConfirm:
        return  null;
      case UserVerifyStatus.verify:
        return L10n.of(context)!.verify;
      case UserVerifyStatus.confirmed:
        return  L10n.of(context)!.confirmed;
      case UserVerifyStatus.rejected:
        return  L10n.of(context)!.rejected;
      case UserVerifyStatus.reverify:
        return  L10n.of(context)!.rejected;
      case UserVerifyStatus.unknown:
        return 'Unknow';
    }
  }
}
