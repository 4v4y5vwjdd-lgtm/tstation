import '../models/translation.dart';

import 'supported_locale.dart';

enum OrderStatus {
  dealerPost(11, 'dealer_post'),
  dealerApply(12, 'dealer_apply'),
  dealerWaiting(14, 'dealer_waiting'),
  dealerRate(15, 'dealer_rate'),
  dealerReply(16, 'dealer_reply'),
  dealerApplying(20, 'dealer_applying'),
  dealerProcessing(20, 'dealer_processing'),
  dealerPaying(20, 'dealer_paying'),
  dealerRating(20, 'dealer_rating'),
  dealerReplying(20, 'dealer_replying');

  static OrderStatus fromId(int id) {
    switch (id) {
      case 11:
        return dealerPost;
      case 12:
        return dealerApply;
      case 14:
        return dealerWaiting;
      case 15:
        return dealerRate;
      case 16:
        return dealerReply;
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
