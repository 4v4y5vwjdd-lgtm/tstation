import '../models/translation.dart';

enum PaymentGateway {
  aliPay(1),
  wechatPay(2);

  static Translation? fromId(int? id) {
    Map<int?, Translation?> paymentGateway = {
      1: const Translation('AliPay', en: 'AliPay', zhHk: '支付寶', zhCn: '支付宝'),
      2: const Translation('WeChatPay', en: 'WeChatPay', zhHk: '微信支付', zhCn: '微信支付'),
      null: null,
    };
    return paymentGateway[id];
  }

  const PaymentGateway(this.id);

  final int id;
}
