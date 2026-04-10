import 'dart:convert';

import '../services/api.dart';
import '../utils/misc.dart';

class MysteryNotComplete {
  final String? comment;
  final List<dynamic>? responses;
  final List<dynamic> reasons;
  final int? lastResponseId;
  final int? dealerId;
  /// 與後端 `mystery_not_completed.doer_id` 一致：盲盒單下為「提出未完成」的申請方用戶 id
  final int? doerId;
  final bool csSupport;
  final bool agree;
  final DateTime createTime;
  final DateTime updateTime;

  MysteryNotComplete({
    this.comment,
    required this.reasons,
    this.responses,
    this.lastResponseId,
    this.dealerId,
    this.doerId,
    required this.csSupport,
    required this.agree,
    required this.createTime,
    required this.updateTime,
  });

  static int? _idFromJson(dynamic v) {
    if (v == null) {
      return null;
    }
    if (v is int) {
      return v;
    }
    return int.tryParse(v.toString());
  }

  static MysteryNotComplete fromJson(Map<String, dynamic> json) {
    return MysteryNotComplete(
      comment: json['comment'],
      reasons: json['reasons'],
      dealerId: _idFromJson(json['dealer_id']),
      doerId: _idFromJson(json['doer_id']),
      responses: json['response'] == null
          ? null
          : (json['response'] is String ? jsonDecode(json['response']) : json['response'] as List)
          .map(
            (e) => {
          'id': e['id'],
          'text': e['text'],
          if (e['images'] != null) 'images': e['images'],
          if (e['timestamp'] != null) 'timestamp': e['timestamp'],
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
