enum PaymentGateway {
  aliPay(0),
  wechatPay(1);

  static String? fieldNamefromId(int? id) {
    switch (id) {
      case 0:
        return '支付寳';
      case 1:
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
