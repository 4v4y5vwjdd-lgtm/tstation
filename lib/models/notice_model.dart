import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';

class NoticeModel{
  final int id;
  final String title;
  final String content;
  final DateTime startAt;
  final int template;
  final String? actionName;
  final Map<String, dynamic>? payload;

  NoticeModel(
      {required this.id,
      required this.title,
      required this.content,
      required this.startAt,
      required this.template,
      this.payload,
      this.actionName});

  factory NoticeModel.fromJson({required Map<String, dynamic> json}){
    return NoticeModel(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      startAt: toUtc(json['start_at']),
      payload: json['payload'],
      template: json['template'],
      actionName: json['action_name'],
    );
  }
  
  static Future<List<NoticeModel>?> checkNotice() async {
    try {
      final response = await Api().get(path: 'api/notice/check');
      if(response?.success ?? false){
        final json = response!.data!['notices'];
        return [for (var notice in json) NoticeModel.fromJson(json: notice)];
      }else{
        return null;
      }
    } catch (e) {
      print('Error checking notice: $e');
      rethrow;
    }
  }

  /// 确认用户已查看公告
  Future<bool> confirmNotice() async {
    try {
      final response = await Api().post(path: 'api/notice/confirm', payload: {'notice_id': id});

      if (response?.success ?? false) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print('Error confirming notice: $e');
      return false;
    }
  }
}