import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';

enum MysteryOrderStatus{
  applying(1, 'Applying'), // 申请中
  pending(2, 'Pending'), // 待支付
  executing(3, 'Executing'), // 执行中
  confirm(4, 'Confirm'), // 待确认
  rate(5, 'Rate'), // 待评价
  debatable(6, 'Debatable'), // 有争议
  cancel(7, 'Cancel'), // 取消订单
  failed(8, 'Failed'), // 订单失败
  withdraw(9, 'Withdraw'), // 取消申请
  complete(10, 'Completed'); // 完成订单
  final int id;
  final String label;
  const MysteryOrderStatus(this.id, this.label);
  static MysteryOrderStatus fromId(int id){
    for (final type in MysteryOrderStatus.values) {
      if (type.id == id) return type;
    }
    // 默认状态
    return MysteryOrderStatus.cancel;
  }
}
extension MysteryOrderStatusLocalized on MysteryOrderStatus{
  String getLocalizedLabel(BuildContext context) {
    switch (this) {
      case MysteryOrderStatus.applying:
        return L10n.of(context)!.pApply;
      case MysteryOrderStatus.executing:
        return L10n.of(context)!.inProgress;
      case MysteryOrderStatus.confirm:
        return L10n.of(context)!.confirming;
      case MysteryOrderStatus.rate:
        return L10n.of(context)!.pRate;
      case MysteryOrderStatus.debatable:
        return L10n.of(context)!.pReply;
      case MysteryOrderStatus.pending:
        return L10n.of(context)!.pendingPayment;
      case MysteryOrderStatus.complete:
        return L10n.of(context)!.mysteryAwaitPartnerReviewStatus;
      case MysteryOrderStatus.failed:
        return L10n.of(context)!.failedOrder;
      case MysteryOrderStatus.cancel:
        return L10n.of(context)!.cancelled;
      case MysteryOrderStatus.withdraw:
        return L10n.of(context)!.cancelApply;
    }
  }
}