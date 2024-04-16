import 'dart:convert';

import '../utils/misc.dart';

class NotCompleted {
  final String? comment;
  final List<dynamic>? responses;
  final List<dynamic> reasons;
  final int? lastResponseId;
  final DateTime createTime;
  final DateTime updateTime;

  /// Not completed deal record
  NotCompleted({
    this.comment,
    required this.reasons,
    this.responses,
    this.lastResponseId,
    required this.createTime,
    required this.updateTime,
  });

  static NotCompleted fromJson(Map<String, dynamic> json) {
    return NotCompleted(
      comment: json['comment'],
      reasons: json['reasons'],
      responses: json['response'] == null
          ? null
          : (json['response'] is String ? jsonDecode(json['response']) : json['response'] as List)
              .map(
                (e) => {
                  'id': e['id'],
                  'text': e['text'],
                },
              )
              .toList(),
      lastResponseId: json['last_response_id'],
      createTime: toUtc(json['created_at']),
      updateTime: toUtc(json['updated_at']),
    );
  }
}
