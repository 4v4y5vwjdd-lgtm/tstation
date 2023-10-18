import '../models/translation.dart';

import 'supported_locale.dart';

enum OrderStatus {
  dealerPost(11, 'dealer_post'),
  dealerApply(12, 'dealer_apply'),
  dealerWaiting(14, 'dealer_waiting'),
  dealerRate(15, 'dealer_rate'),
  dealerReply(16, 'dealer_reply'),
  dealerDone(18, 'dealer_done'),
  dealerCancelDealing(19, 'dealer_cancel_dealing'),
  doerApplying(20, 'doer_applying'),
  doerProcessing(21, 'doer_processing'),
  doerPaying(22, 'doer_pay'),
  doerRating(23, 'doer_rate'),
  doerCancelDealing(26, 'doer_cancel_dealing'),
  doerDone(29, 'doer_done'),
  doerFail(30, 'doer_fail'),
  doerReplying(32, 'doer_reply');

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
      case 18:
        return dealerDone;
      case 19:
        return dealerCancelDealing;
      case 20:
        return doerApplying;
      case 21:
        return doerProcessing;
      case 22:
        return doerPaying;
      case 23:
        return doerRating;
      case 26:
        return doerCancelDealing;
      case 29:
        return doerDone;
      case 30:
        return doerFail;
      case 32:
        return doerReplying;
      default:
        return dealerPost;
    }
  }

  static List<OrderStatus> postStatuses = [
    OrderStatus.dealerPost,
    OrderStatus.dealerApply,
    OrderStatus.dealerWaiting,
    OrderStatus.dealerRate,
    OrderStatus.dealerReply,
  ];
  static List<OrderStatus> doStatuses = [
    OrderStatus.doerApplying,
    OrderStatus.doerProcessing,
    OrderStatus.doerPaying,
    OrderStatus.doerRating,
    OrderStatus.doerReplying,
  ];
  static List<OrderStatus> partnerDoStatuses = [
    OrderStatus.doerDone,
    OrderStatus.doerFail,
    OrderStatus.doerCancelDealing,
  ];
  static List<OrderStatus> partnerPostStatuses = [
    OrderStatus.dealerDone,
    OrderStatus.dealerCancelDealing,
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
