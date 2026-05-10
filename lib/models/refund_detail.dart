import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import 'mystery_order.dart';
import 'mystery_payment.dart';
import 'order.dart';
import 'payment.dart';
import 'refund.dart';

class RefundDetail {
  final Refund refund;

  final MysteryPayment? mysteryPayment; // 服务支付
  final Payment? dealPayment;       // 任务支付

  final MysteryOrder? mysteryOrder;     // 服务订单
  final Order? order;           // 任务订单

  RefundDetail({
    required this.refund,
    this.mysteryPayment,
    this.dealPayment,
    this.mysteryOrder,
    this.order,
  });

  factory RefundDetail.fromJson(Map<String, dynamic> json) {
    getIt.get<Logger>().i(json);
    return RefundDetail(
      refund: Refund.fromJson(json['refund']),
      mysteryPayment: json['mystery_payment'] != null
          ? MysteryPayment.fromJson(json['mystery_payment'])
          : null,
      dealPayment: json['deal_payment'] != null
          ? Payment.fromJson(json['deal_payment'])
          : null,
      mysteryOrder: json['mysteryOrder'] != null
          ? MysteryOrder.fromJson(json['mysteryOrder'])
          : null,
      order: json['order'] != null
          ? Order.fromJson(json['order'])
          : null,
    );
  }

  static Future<RefundDetail?> getDetail({required int refundId})async{
    final res = await Api().get(path: 'api/refund/detail/$refundId');
    if(res?.success ??false){
      return RefundDetail.fromJson(res!.data!);
    }else{
      return null;
    }
  }
}