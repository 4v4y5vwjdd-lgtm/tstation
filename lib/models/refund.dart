import '../services/api.dart';
import '../utils/misc.dart';

class Refund {
  final int id;
  final num refundAmount;
  final String paymentId;
  final String refundNo;
  final String refundId;
  final String paymentType;
  final String refundStatus;
  final String refundType;
  final int refundReasonId;
  final DateTime? updatedTime;
  final DateTime? createdTime;
  final int refundMethod;

  Refund({
    required this.id,
    required this.paymentId,
    required this.refundNo,
    required this.refundId,
    required this.paymentType,
    required this.refundStatus,
    required this.refundType,
    required this.refundReasonId,
    required this.updatedTime,
    required this.createdTime,
    required this.refundMethod,
    required this.refundAmount,
  });

  static Refund fromJson(Map<String, dynamic> json) {
    return Refund(
        id: json['id'],
        paymentId: json['payment_id'],
        refundNo: json['refund_no'],
        refundId: json['refund_id'],
        paymentType: json['payment_type'],
        refundStatus: json['refund_status'],
        refundType: json['refund_type'],
        refundReasonId: json['refund_reason_id'],
        updatedTime: json['updated_at'] != null ?  toUtc(json['updated_at']) : null,
        createdTime: json['created_at'] != null ? toUtc(json['created_at']) : null,
        refundAmount: json['refund_amount'],
        refundMethod: json['refund_method']);
  }

  static Future<Refund?> fetchRefund({required int id}) async{
    final res = await Api().get(path: 'api/refund/$id');
    if(res?.success ?? false){
      return Refund.fromJson(res!.data!['refund']);
    }else{
      return null;
    }
  }

}
