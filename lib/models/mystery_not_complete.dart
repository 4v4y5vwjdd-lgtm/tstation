import 'dart:convert';

import '../services/api.dart';
import '../utils/misc.dart';

class MysteryNotComplete {
  final String? comment;
  final List<dynamic>? responses;
  final List<dynamic> reasons;
  final int? lastResponseId;
  final bool csSupport;
  final bool agree;
  final DateTime createTime;
  final DateTime updateTime;

  MysteryNotComplete({
    this.comment,
    required this.reasons,
    this.responses,
    this.lastResponseId,
    required this.csSupport,
    required this.agree,
    required this.createTime,
    required this.updateTime,
  });

  static MysteryNotComplete fromJson(Map<String, dynamic> json) {
    return MysteryNotComplete(
      comment: json['comment'],
      reasons: json['reasons'],
      responses: json['response'] == null
          ? null
          : (json['response'] is String ? jsonDecode(json['response']) : json['response'] as List)
          .map(
            (e) => {
          'id': e['id'],
          'text': e['text'],
          if (e['images'] != null) 'images': e['images'],
        },
      )
          .toList(),
      agree: json['agree'] == 1,
      csSupport: json['cs_support'] == 1,
      lastResponseId: json['last_response_id'],
      createTime: toUtc(json['created_at']),
      updateTime: toUtc(json['updated_at']),
    );
  }

  static Future<MysteryNotComplete?>  requestCustomerSupport({required int orderId})async{
    var res = await Api().get(path: 'api/mystery_debate/csSupport/$orderId');
    if (res?.success ?? false) {
      return MysteryNotComplete.fromJson(res!.data!);
    } else {
      print(res?.message);
      return null;
    }
  }
}
