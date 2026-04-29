import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:requests/requests.dart';

import '../config/definition.dart';
import '../enums/user_verify_status.dart';
import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';

class IdentityVerifyModel {
  // ── 表单字段 ──────────────────────────────────────────────────
  final String idName;
  final String idNumber;
  final DateTime dateOfBirth;
  final bool isMale;
  final String email;

  // ── 本地文件（仅上传用，fromJson 不填此项）────────────────────
  final File? idFrontFile;
  final File? selfieFile;

  // ── 服务端返回（fromJson 填入，本地创建时为 null）────────────
  final String? idFrontFileName; // 服务端存储的文件名
  final String? selfieFileName;
  final String? idFrontUrl;
  final String? selfieUrl;
  final UserVerifyStatus status;
  final String? rejectedReason;
  final DateTime? reviewedAt;

  const IdentityVerifyModel({
    required this.idName,
    required this.idNumber,
    required this.dateOfBirth,
    required this.isMale,
    required this.email,
    this.idFrontFile,
    this.selfieFile,
    this.idFrontFileName,
    this.selfieFileName,
    this.status = UserVerifyStatus.pending,
    this.rejectedReason,
    this.reviewedAt,
    this.idFrontUrl,
    this.selfieUrl
  });



  // ── 从服务端 JSON 反序列化 ────────────────────────────────────
  factory IdentityVerifyModel.fromJson(Map<String, dynamic> json) {
    return IdentityVerifyModel(
      idName: json['id_name'] as String,
      idNumber: json['id_number'] as String,
      dateOfBirth:toUtc(json['date_of_birth'] as String),
      isMale: (json['gender'] as String) == 'M',
      email: json['email'] as String,
      idFrontFileName: json['id_front_file'] as String?,
      selfieFileName: json['selfie_file'] as String?,
      status: UserVerifyStatus.values.firstWhere(
            (e) => e.name == (json['status'] as String),
        orElse: () => UserVerifyStatus.pending,
      ),
      rejectedReason: json['rejected_reason'] as String?,
      reviewedAt: json['reviewed_at'] != null
          ? toUtc(json['reviewed_at'] as String)
          : null,
      idFrontUrl: json['id_front_url'],
      selfieUrl: json['selfie_url']
    );
  }



  // ── copyWith：用于状态流转时更新部分字段 ─────────────────────
  IdentityVerifyModel copyWith({
    String? idName,
    String? idNumber,
    DateTime? dateOfBirth,
    bool? isMale,
    String? email,
    File? idFrontFile,
    File? selfieFile,
    String? idFrontFileName,
    String? selfieFileName,
    UserVerifyStatus? status,
    String? rejectedReason,
    DateTime? reviewedAt,
    String? idFrontUrl,
    String? selfieUrl
  }) {
    return IdentityVerifyModel(
      idName: idName ?? this.idName,
      idNumber: idNumber ?? this.idNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      isMale: isMale ?? this.isMale,
      email: email ?? this.email,
      idFrontFile: idFrontFile ?? this.idFrontFile,
      selfieFile: selfieFile ?? this.selfieFile,
      idFrontFileName: idFrontFileName ?? this.idFrontFileName,
      selfieFileName: selfieFileName ?? this.selfieFileName,
      status: status ?? this.status,
      rejectedReason: rejectedReason ?? this.rejectedReason,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      idFrontUrl: idFrontUrl ?? this.idFrontUrl,
      selfieUrl: selfieUrl ?? this.selfieUrl
    );
  }

  Future<DealResponse?> identityVerify(bool hadIdFront) async{
    try{
      final url = Uri.https(AppConnectivity.appHost, '/api/verify/identity');
      var request = http.MultipartRequest('POST', url);
      request.headers.addAll(Api().defaultHeaders);

      List<Future<http.MultipartFile>> futures = [];


      if (idFrontFile != null) {
        futures.add(
            http.MultipartFile.fromPath(
              'id_front',
              idFrontFile!.path,
              filename: idFrontFile!.path.split('/').last,
            )
        );
      }

      if (selfieFile != null) {
        futures.add(
            http.MultipartFile.fromPath(
              'selfie',
              selfieFile!.path,
              filename: selfieFile!.path.split('/').last,
            )
        );
      }
      if (futures.isNotEmpty) {
        final List<http.MultipartFile> multipartFiles = await Future.wait(futures);
        request.files.addAll(multipartFiles);
      }
      request.fields.addAll({
        'id_name': idName,
        'id_number': idNumber,
        'email': email,
        'gender': isMale ? 'M' : 'F',
        'date_of_birth': dateOfBirth.toIso8601String().split('T').first,
        'had_id_front': hadIdFront ? '1' : '0'
      });
      final response = await  request.send();
      final res = await http.Response.fromStream(response);
      final dealResponse = DealResponse.fromJson(res.json(), ResponseInfo.fromResponse(res));
      getIt.get<Logger>().d(res.body);
      return dealResponse;
    }catch(e, s){
      getIt.get<Logger>().e(e, stackTrace: s);
      return null;
    }
  }

  static Future<IdentityVerifyModel?> getLasterModel()async{
    final res = await Api().get(path: 'api/verify/identity');
    if(res?.success ?? false){
      getIt.get<Logger>().d(res!.data!['identity']);
      return IdentityVerifyModel.fromJson(res!.data!['identity']);
    }
    getIt.get<Logger>().d(res?.message);
    return null;
  }
}