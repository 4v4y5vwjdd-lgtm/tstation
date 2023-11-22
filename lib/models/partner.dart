import 'dart:async';

import '../services/api.dart';
import 'user_title.dart';
import '../../../utils/toast.dart';

class Partner {
  final int id;
  final String username;
  final String avatar;
  final String? phone;
  final UserTitle title;
  final String lastname;
  final int? applyTimestamp;
  final String dob;
  final String registerDate;
  final String? email;
  final String? description;
  final bool showTitle;
  final bool showAge;

  Partner({
    required this.id,
    required this.username,
    required this.lastname,
    required this.title,
    required this.dob,
    required this.registerDate,
    required this.email,
    required this.phone,
    required this.description,
    required this.avatar,
    this.applyTimestamp,
    required this.showTitle,
    required this.showAge,
  });

  static Partner fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> userData = json['user'];
    return Partner(
      id: userData['id'],
      username: userData['username'],
      lastname: userData['lastname'] ?? userData['username'],
      title: UserTitle.fromJson(userData['title']),
      dob: userData['dob'],
      registerDate: userData['created_at'],
      email: userData['email'],
      phone: userData['phone']['number'],
      description: userData['des'],
      avatar: userData['photo_url'],
      applyTimestamp: json['timestamp'],
      showAge: userData['show_age'] == 1,
      showTitle: userData['show_title'] == 1,
    );
  }

  static Future<Map<String, dynamic>> fetchPartnerScores({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/review/score/$id',
    );
    if (res?.success ?? false) {
      return res!.data!;
    } else {
      AppToast.alert('無法取得記錄');
      return {};
    }
  }

  static Future<List<dynamic>> getReportReason() async {
    var res = await Api().get(
      path: '/api/report/reason/user',
    );
    if (res?.success ?? false) {
      return res?.data!['reason'];
    } else {
      AppToast.alert('無法取得記錄');
      return [];
    }
  }

  static Future<void> reportUser({
    required int id,
    String? comment,
    required String reasonId,
    List<String>? images,
  }) async {
    try {
      var res = await Api().post(path: '/api/report/user', payload: {
        'id': id,
        'comment': comment,
        'reasons': reasonId,
        'images': images,
      });
      if (res?.success ?? false) {
        AppToast.success('已舉報');
      } else {
        if (res?.message == 'Already Reported') {
          AppToast.warn('不能重複舉報同一個用戶');
        }
        AppToast.alert('發生錯誤');
      }
    } on TimeoutException catch (_) {
      AppToast.alert('Timeout');
    }
  }
}
