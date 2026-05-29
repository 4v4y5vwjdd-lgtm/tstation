import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../services/api.dart';
import '../utils/misc.dart';
import '../utils/toast.dart';

class NotCompleted {
  final String? comment;
  final List<dynamic>? responses;
  final List<dynamic> reasons;
  final int? lastResponseId;
  /// 與後端 `deal_not_completed.dealer_id` 一致：普通任務下為「提出未完成」的一方用戶 id
  final int? dealerId;
  final int? doerId;
  final bool csSupport;
  final bool agree;
  final DateTime createTime;
  final DateTime updateTime;

  /// Not completed deal record
  /// Reply/Fail status
  NotCompleted({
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

  static NotCompleted fromJson(Map<String, dynamic> json) {
    GetIt.I.get<Logger>().i(json);
    return NotCompleted(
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

  static Future<NotCompleted?> requestCustomerSupport(int dealId) async {
    var res = await Api().get(path: '/api/reply/cs/$dealId');
    if (res?.success ?? false) {
      return NotCompleted.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<NotCompleted?> getNotCompleted(int id) async {
    var res = await Api().get(path: '/api/reply/detail/$id');
    if (res?.success ?? false) {
      return NotCompleted.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
}
