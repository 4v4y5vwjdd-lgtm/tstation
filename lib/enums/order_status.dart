import '../models/translation.dart';
import 'supported_locale.dart';

enum OrderStatus {
  dealerPost(11, 'dealer_post'),
  dealerApply(12, 'dealer_apply'),
  dealerWaiting(13, 'dealer_waiting'),
  dealerRate(14, 'dealer_rate');

  static OrderStatus fromId(int id) {
    switch (id) {
      case 11:
        return dealerPost;
      case 12:
        return dealerApply;
      case 13:
        return dealerWaiting;
      case 14:
        return dealerRate;
      default:
        return dealerPost;
    }
  }

  static String getName(Map<String, dynamic> json, SupportedLocale locale) {
    switch (locale) {
      case SupportedLocale.en:
        return Translation.fromFieldName('name', json).en;
      case SupportedLocale.zhCn:
        return Translation.fromFieldName('name', json).zhCn ?? '';
      case SupportedLocale.zhHk:
        return Translation.fromFieldName('name', json).zhHk ?? '';
      default:
        return 'Unsupported locale / Unknown status';
    }
  }

  const OrderStatus(this.id, this.fieldName);

  final int id;
  final String fieldName;
}
