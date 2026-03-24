import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import 'withdraw_bank.dart';

class UserVerifyData{
  final String idName;
  final String idNumber;
  final String email;
  final String? bankCode;
  final String? branchCode;
  final int? bankName;
  final String? accountNumber;
  final String fpsNumber;
  final String status;
  final String? customBank;
  final File? idFrontFile; // 上传
  final String? idFrontUrl;  // 展示
  final WithdrawBank? bankInfo;
  const UserVerifyData({
    required this.idName,
    required this.idNumber,
    required this.email,
    this.bankCode,
    this.branchCode,
    this.accountNumber,
    this.bankName,
    this.status = 'pending',
    required this.fpsNumber,
    this.customBank,
    this.idFrontFile,
    this.idFrontUrl,
    this.bankInfo
  });

  static UserVerifyData fromJson({required Map<String, dynamic> json}) {
    getIt.get<Logger>().i(json);
    return UserVerifyData(
        idName: json['id_name'],
        idNumber: json['id_number'],
        email: json['email'],
        bankCode: json['bank_code'],
        branchCode: json['branch_code'],
        accountNumber: json['account_number'],
        bankName: json['bank_name'],
        idFrontUrl: json['id_front_url'],
        fpsNumber: json['fps_number'],
        status: json['status'],
        customBank: json['custom_bank'],
        bankInfo: json['bank_info'] != null ? WithdrawBank.fromJson(json['bank_info']) : null);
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
  static Future<UserVerifyData?> fetchVerifyById({required int id}) async{
    final res = await Api().get(path: 'api/user-verify/$id');
    if(res?.success ?? false){
      return UserVerifyData.fromJson(json: res!.data!['verify']);
    }else{
      return null;
    }
  }
  static Future<bool> userVerify({required UserVerifyData data}) async{
    final payload = data.toJson();
    final url = Uri.https(AppConnectivity.appHost, 'api/user-verify/verify');
    var request = http.MultipartRequest('POST', url);
    request.headers.addAll(Api().defaultHeaders);
    request.files.add(await http.MultipartFile.fromPath(
      'id_front',
      data.idFrontFile!.path,
      filename: data.idFrontFile!.path.split('/').last,
    ));
    await fillMultipartRequest(request, payload);
    final response = await  request.send();
    return response.statusCode == 200;
  }
  static Future<void> fillMultipartRequest(http.MultipartRequest request, Map<String, dynamic> data) async {
    for (var entry in data.entries) {
      var key = entry.key;
      var value = entry.value;

      if (value is File) {
        request.files.add(await http.MultipartFile.fromPath(
          key,
          value.path,
          filename: value.path.split('/').last,
        ));
      } else if (value != null) {
        request.fields[key] = value.toString();
      }
    }
  }


}

