enum UserVerifyStatus {
  draft,           // 草稿填写中（初始 / 重新填写）
  pendingConfirm,  // 用户已填完，等待确认
  pending,   // 用户确认后，等待管理员审核
  confirmed,        // 审核通过
  rejected,        // 审核拒绝
}

extension VerifyStatusX on UserVerifyStatus {
  bool get canEdit =>
      this == UserVerifyStatus.draft ||
          this == UserVerifyStatus.rejected ||
          this == UserVerifyStatus.confirmed; // 通过后也可重新提交

  bool get isReadOnly => this == UserVerifyStatus.pending;

  bool get isPendingConfirm => this == UserVerifyStatus.pendingConfirm;

  String label(dynamic l10n) {
    switch (this) {
      case UserVerifyStatus.draft:
        return '填写中';
      case UserVerifyStatus.pendingConfirm:
        return '等待确认';
      case UserVerifyStatus.pending:
        return '审核中';
      case UserVerifyStatus.confirmed:
        return '已通过';
      case UserVerifyStatus.rejected:
        return '已拒绝';
    }
  }
}
