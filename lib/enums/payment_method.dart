import '../models/translation.dart';

enum PaymentGateway {
  aliPay(1),
  wechatPay(2);

  static Translation? fromId(int? id) {
    switch (id) {
      case 1:
        return const Translation('AliPay', en: 'AliPay', zhHk: '支付寶', zhCn: '支付宝');
      case 2:
        return const Translation('WeChatPay', en: 'WeChatPay', zhHk: '微信支付', zhCn: '微信支付');
      case null:
        return null;
      default:
        return const Translation('AliPay', en: 'AliPay', zhHk: '支付寶', zhCn: '支付宝');
    }
  }

  const PaymentGateway(this.id);

  final int id;
}
