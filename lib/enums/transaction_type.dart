import '../l10n/l10n.dart';
import '../main.dart';

enum TransactionType {
  accept,   // 付款
  complete, // 收款
  refund, // 退款
  withdrawn; //提现

  static TransactionType fromFieldName(String name) {
    return TransactionType.values.where((e) => e.name == name).first;
  }

  String localizedName() {
    Map<TransactionType, String> map = {
      accept: L10n.of(navigatorKey.currentContext!)!.pay,
      complete: L10n.of(navigatorKey.currentContext!)!.receive,
      refund: L10n.of(navigatorKey.currentContext!)!.refund,
      withdrawn:L10n.of(navigatorKey.currentContext!)!.withdrawal,
    };
    return map[this] ?? 'invalid type';
  }
}
