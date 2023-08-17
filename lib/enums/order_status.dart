enum OrderStatus {
  post(11);

  static OrderStatus fromId(int id) {
    switch (id) {
      case 11:
        return post;
      default:
        return post;
    }
  }

  const OrderStatus(this.id);

  final int id;
}
