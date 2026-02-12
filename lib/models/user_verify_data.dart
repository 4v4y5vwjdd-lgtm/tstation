import 'dart:convert';
import 'dart:io';

class UserVerifyData{
  final String idName;
  final String idNumber;
  final String email;
  final String bankCode;
  final String branchCode;
  final String bankName;
  final String accountNumber;
  final String? fpsNumber;
  final String? customBank;
  final File idFrontImage;

  const UserVerifyData({
    required this.idName,
    required this.idNumber,
    required this.email,
    required this.bankCode,
    required this.branchCode,
    required this.accountNumber,
    required this.bankName,
    this.fpsNumber,
    this.customBank,
    required this.idFrontImage,
  });

  Future<Map<String, dynamic>> toJson() async{
    final base64 = await fileToBase64(idFrontImage);
    return {
      'id_name': idName,
      'id_number': idNumber,
      'email': email,
      'bank_code':bankCode,
      'branch_code': branchCode,
      'account_number': accountNumber,
      'fps_number': fpsNumber,
      'id_front': base64,
      'bank_name': bankName,
    };
  }
}

Future<String> fileToBase64(File file) async {
  final bytes = await file.readAsBytes();
  return base64Encode(bytes);
}