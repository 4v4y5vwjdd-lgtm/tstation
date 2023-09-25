import '../models/translation.dart';

import 'supported_locale.dart';

enum OrderStatus {
  dealerPost(11, 'dealer_post'),
  dealerApply(12, 'dealer_apply'),
  dealerWaiting(14, 'dealer_waiting'),
  dealerRate(15, 'dealer_rate'),
  dealerReply(16, 'dealer_reply'),
  doerApplying(20, 'doer_applying'),
  doerProcessing(21, 'doer_processing'),
  doerPaying(22, 'doer_paying'),
  doerRating(23, 'doer_rating'),
  doerReplying(32, 'doer_replying');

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
      case 20:
        return doerApplying;
      case 21:
        return doerProcessing;
      case 22:
        return doerPaying;
      case 23:
        return doerRating;
      case 32:
        return doerReplying;
      default:
        return dealerPost;
    }
  }

  static List<OrderStatus> createStatuses = [
    OrderStatus.dealerPost,
    OrderStatus.dealerApply,
    OrderStatus.dealerWaiting,
    OrderStatus.dealerRate,
    OrderStatus.dealerReply,
  ];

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
