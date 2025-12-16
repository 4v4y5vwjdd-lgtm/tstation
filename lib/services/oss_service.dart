
import 'dart:io';

import 'package:dio/src/response.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_oss_aliyun/flutter_oss_aliyun.dart';

class OssService{
  late final Client _client;
  final _stsUrl = 'mockUrl';
  final _endPoint = dotenv.env['OSS_ENDPOINT']!;
  final _bucket = dotenv.env['jbj-live-buket']!;
  final _role = dotenv.env['OSS_ROLE'];


  OssService(){
    _client = Client.init(
        stsUrl: _stsUrl,
        ossEndpoint: _endPoint,
        bucketName: _bucket);
  }

  Future<Response> uploadImageForMysteryDeal(
      {required int dealId, required String filePath}) async {
    final ext = filePath.split('.').last.toLowerCase();
    return await _client.putObjectFile(
      filePath,
      fileKey: 'mystery/$dealId.$ext',
      option: PutRequestOption(
        onSendProgress: (count, total) {
          print('send: count = $count, and total = $total');
        },
        onReceiveProgress: (count, total) {
          print('receive: count = $count, and total = $total');
        },
        aclModel: AclMode.private,
      ),

    );
  }
}