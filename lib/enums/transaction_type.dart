import '../l10n/l10n.dart';
import '../main.dart';

enum TransactionType {
  accept,
  complete,
  refund,
  withdrawn;

  static TransactionType fromFieldName(String name) {
    return TransactionType.values.where((e) => e.name == name).first;
  }

  String localizedName() {
    Map<TransactionType, String> _map = {
      accept: L10n.of(navigatorKey.currentContext!)!.pay,
      complete: L10n.of(navigatorKey.currentContext!)!.receive,
      refund: L10n.of(navigatorKey.currentContext!)!.refund,
      withdrawn: '提現',
    };
    return _map[this] ?? 'invalid type';
  }
}
