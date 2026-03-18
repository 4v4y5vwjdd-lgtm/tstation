import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:path_provider/path_provider.dart';

import '../services/api.dart';

class UserVerifyData{
  final String idName;
  final String idNumber;
  final String email;
  final String bankCode;
  final String branchCode;
  final String bankName;
  final String accountNumber;
  final String? fpsNumber;
  final String status;
  final String? customBank;
  final String imageBase64;

  const UserVerifyData({
    required this.idName,
    required this.idNumber,
    required this.email,
    required this.bankCode,
    required this.branchCode,
    required this.accountNumber,
    required this.bankName,
    this.status = 'pending',
    this.fpsNumber,
    this.customBank,
    required this.imageBase64,
  });

  static UserVerifyData fromJson({required Map<String, dynamic> json}) {
    return UserVerifyData(
        idName: json['id_name'],
        idNumber: json['id_number'],
        email: json['email'],
        bankCode: json['bank_code'],
        branchCode: json['branch_code'],
        accountNumber: json['account_number'],
        bankName: json['bank_name'],
        imageBase64: json['id_front_image'],
        fpsNumber: json['fps_number'],
        status: json['status'],
        customBank: json['custom_bank']);
  }

  Map<String, dynamic> toJson() {
    return {
      'id_name': idName,
      'id_number': idNumber,
      'email': email,
      'bank_code':bankCode,
      'branch_code': branchCode,
      'account_number': accountNumber,
      'fps_number': fpsNumber,
      'id_front': imageBase64,
      'bank_name': bankName,
      'status': status
    };
  }
  
  static Future<UserVerifyData?> fetchVerify() async{
    final res = await Api().get(path: 'api/user-verify/verify');
    if(res?.success ?? false){
      return UserVerifyData.fromJson(json: res!.data!['verify']);
    }else{
      return null;
    }
  }


}

