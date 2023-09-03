enum OrderStatus {
  dealerPost(11, 'dealer_post'),
  dealerApply(12, 'dealer_apply');

  static OrderStatus fromId(int id) {
    switch (id) {
      case 11:
        return dealerPost;
      case 12:
        return dealerApply;
      default:
        return dealerPost;
    }
  }

  const OrderStatus(this.id, this.fieldName);

  final int id;
  final String fieldName;
}
