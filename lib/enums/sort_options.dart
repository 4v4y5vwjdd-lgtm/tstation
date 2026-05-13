import '../l10n/l10n.dart';
import '../main.dart';

enum SortOption {
  priceDesc,
  priceASC,
  durationDesc,
  durationASC;
  String localizedName() {
    Map<SortOption, String> map = {
      priceDesc: L10n.of(navigatorKey.currentContext!)!.priceDesc,
      priceASC: L10n.of(navigatorKey.currentContext!)!.priceAsc,
      durationDesc: L10n.of(navigatorKey.currentContext!)!.durationDesc,
      durationASC:L10n.of(navigatorKey.currentContext!)!.durationDesc,
    };
    return map[this] ?? 'invalid type';
  }
}

enum ExecutionType{
  online,
  offline,
  noLimit,
  all;
  String localizedName() {
  Map<ExecutionType, String> map = {
    online: L10n.of(navigatorKey.currentContext!)!.online,
    offline: L10n.of(navigatorKey.currentContext!)!.offline,
    all: L10n.of(navigatorKey.currentContext!)!.all,
    noLimit: L10n.of(navigatorKey.currentContext!)!.noLimit2,
  };
  return map[this] ?? 'invalid type';
}
}