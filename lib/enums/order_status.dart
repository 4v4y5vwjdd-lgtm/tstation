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

  const OrderStatus(this.id, this.fieldName);

  final int id;
  final String fieldName;
}
