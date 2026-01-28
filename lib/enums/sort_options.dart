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