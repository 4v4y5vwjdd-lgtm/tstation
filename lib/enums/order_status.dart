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

  static final Map<int, OrderStatus> _idMap = {
    for (var status in OrderStatus.values) status.id: status,
  };

  static OrderStatus fromId(int id) {
    return _idMap[id] ?? OrderStatus.dealerPost;
  }

  /// Statuses used in post deal tabs in user profile
  static List<OrderStatus> postStatuses = [
    OrderStatus.dealerPost,
    OrderStatus.dealerApply,
    OrderStatus.dealerWaiting,
    OrderStatus.dealerRate,
    OrderStatus.dealerReply,
  ];

  /// Statuses used in do deal tabs in user profile
  static List<OrderStatus> doStatuses = [
    OrderStatus.doerApplying,
    OrderStatus.doerProcessing,
    OrderStatus.doerPaying,
    OrderStatus.doerRating,
    OrderStatus.doerReplying,
  ];

  /// Statuses used in post deal tabs in partner details
  static List<OrderStatus> partnerPostStatuses = [
    OrderStatus.dealerDone,
    OrderStatus.dealerCancelDealing,
  ];

  /// Statuses used in do deal tabs in partner details
  static List<OrderStatus> partnerDoStatuses = [
    OrderStatus.doerDone,
    OrderStatus.doerFail,
    OrderStatus.doerCancelDealing,
  ];

  const OrderStatus(this.id, this.name);

  final int id;
  final String name;
}
