import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';

class WithdrawDetailModel {
  final String tranNo;
  final num amount;
  final num finalAmount;
  final DateTime createTime;
  final num? tax;
  final num withdrawFee;
  final String status;
  final String fps;
  final String withdrawNo;
  final String? accountBank;
  final String? accountNo;
  final DateTime? paidAt;
  final String? payRemark;

  WithdrawDetailModel({
    required this.tranNo,
    required this.amount,
    required this.finalAmount,
    required this.createTime,
    required this.tax,
    required this.withdrawFee,
    required this.status,
    required this.fps,
    required this.withdrawNo,
    this.accountBank,
    this.accountNo,
    this.paidAt,
    this.payRemark,
  });

  factory WithdrawDetailModel.fromJson(Map<String, dynamic> json) {
    return WithdrawDetailModel(
        tranNo: json['trans_no'],
        amount: json['amount'],
        finalAmount: json['final_amount'],
        createTime: toUtc(json['create_time']),
        tax: json['tax'],
        withdrawFee: json['withdraw_fee'],
        status: json['status'],
        fps: json['fps'],
        withdrawNo: json['withdraw_no'],
        accountBank: json['bank_name'],
        accountNo: json['bank_account'],
        paidAt: json['paid_at'] == null ? null : toUtc(json['paid_at']),
    payRemark: json['pay_remark']);
  }

  static Future<WithdrawDetailModel?> fetch(int id) async {
    // user_withdraw ID
    try {
      final res = await Api().get(path: 'api/user/withdraw/$id');
      if (res?.success ?? false) {
        getIt.get<Logger>().e(res!.data!);
        return WithdrawDetailModel.fromJson(res.data!);
      }
    } catch (e) {
      getIt.get<Logger>().e(e);
    }
    return null;
  }
}
