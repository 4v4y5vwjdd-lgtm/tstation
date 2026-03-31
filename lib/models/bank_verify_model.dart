import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../enums/user_verify_status.dart';
import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import 'withdraw_bank.dart';

class BankVerifyModel {
  final int userId;           // 必填
  final UserVerifyStatus status;        // 必填
  final String fpsNumber;     // 必填
  final String accountName;
  final int? bankId;
  final String? customBankName;
  final String? bankCode;
  final String? branchCode;
  final String? accountNumber;
  final String? rejectedReason;
  final int? reviewedBy;
  final DateTime? reviewedAt;
  final WithdrawBank? bank;

  BankVerifyModel({
    required this.userId,
    required this.status,
    required this.fpsNumber,
    required this.accountName,
    this.bankId,
    this.customBankName,
    this.bankCode,
    this.branchCode,
    this.accountNumber,
    this.rejectedReason,
    this.reviewedBy,
    this.reviewedAt,
    this.bank
  });

  /// 从 JSON 构造对象
  factory BankVerifyModel.fromJson(Map<String, dynamic> json) {
    return BankVerifyModel(
      userId: json['user_id'],
      status: VerifyStatusX.fromString(json['status']),
      fpsNumber: json['fps_number'],

      bankId: json['bank_id'] as int?,
      customBankName: json['custom_bank_name'] as String?,
      bankCode: json['bank_code'] as String?,
      branchCode: json['branch_code'] as String?,
      accountNumber: json['account_number'] as String?,
      rejectedReason: json['rejected_reason'] as String?,
      reviewedBy: json['reviewed_by'] as int?,
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.tryParse(json['reviewed_at'].toString())
          : null,
      bank: json['bank'] != null
          ? WithdrawBank.fromJson(json['bank'])
          : null,
      accountName: json['account_name']
    );
  }

  /// 转换为 JSON 映射   用于上传验证
  Map<String, dynamic> toJson() {
    return {
      'fps_number': fpsNumber,
      'bank_id': bankId,
      'custom_bank_name': customBankName,
      'bank_code': bankCode,
      'branch_code': branchCode,
      'account_number': accountNumber,
    };
  }

  /// 拷贝方法
  BankVerifyModel copyWith({
    int? userId,
    UserVerifyStatus? status,
    String? fpsNumber,
    int? bankId,
    String? customBankName,
    String? bankCode,
    String? branchCode,
    String? accountNumber,
    String? rejectedReason,
    int? reviewedBy,
    DateTime? reviewedAt,
    WithdrawBank? bank,
    String? accountName,
  }) {
    return BankVerifyModel(
      userId: userId ?? this.userId,
      status: status ?? this.status,
      fpsNumber: fpsNumber ?? this.fpsNumber,
      bankId: bankId ?? this.bankId,
      customBankName: customBankName ?? this.customBankName,
      bankCode: bankCode ?? this.bankCode,
      branchCode: branchCode ?? this.branchCode,
      accountNumber: accountNumber ?? this.accountNumber,
      rejectedReason: rejectedReason ?? this.rejectedReason,
      reviewedBy: reviewedBy ?? this.reviewedBy,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      bank: bank??this.bank,
      accountName: accountName ?? this.accountName
    );
  }
  
  Future<bool> submit()async{
    final res = await Api().post(path: 'api/verify/bank', payload: toJson());
    if(res?.success ?? false){
      return true;
    }
    return false;
  }

  static Future<BankVerifyModel?> getModel()async{
    final res = await Api().get(path: 'api/verify/bank');
    if(res?.success ?? false){
      return BankVerifyModel.fromJson(res!.data!['bank']);
    }
    return null;
  }
}