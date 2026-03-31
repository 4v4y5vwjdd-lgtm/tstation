enum UserVerifyStatus {
  pending,           // 草稿填写中（初始 / 重新填写）
  pendingConfirm,   // 用户已填完，等待确认
  verify,           // 用户确认后，等待管理员审核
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
      default:
        return UserVerifyStatus.unknown;
    }
  }
  String label(dynamic l10n) {
    switch (this) {
      case UserVerifyStatus.pending:
        return '填写中';
      case UserVerifyStatus.pendingConfirm:
        return '等待确认';
      case UserVerifyStatus.verify:
        return '审核中';
      case UserVerifyStatus.confirmed:
        return '已通过';
      case UserVerifyStatus.rejected:
        return '已拒绝';
      case UserVerifyStatus.unknown:
        return '未知';
    }
  }
}
