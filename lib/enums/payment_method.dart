enum PaymentGateway {
  aliPay(1),
  wechatPay(2);

  static String? fieldNamefromId(int? id) {
    switch (id) {
      case 1:
        return '支付寳';
      case 2:
        return '微信支付';
      case null:
        return null;
      default:
        return '支付寳';
    }
  }

  const PaymentGateway(this.id);

  final int id;
}
