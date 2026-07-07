import 'dart:async';

import 'package:flutter/material.dart';

import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/apply_status.dart';
import '../enums/user_verify_status.dart';
import '../l10n/l10n.dart';
import '../services/api.dart';
import 'user_title.dart';

class Partner {
  final int id;
  final String username;
  final String avatar;
  final String? phone;
  final UserTitle title;
  final String lastname;
  final int? applyTimestamp;
  final String? dob;
  final String registerDate;
  final String? email;
  final String? description;
  final Map<String, dynamic>? scores;
  final bool showTitle;
  final bool showAge;
  final ApplyStatus applyStatus;
  final String? jbjNo;
  final UserVerifyStatus kyc;
  final DateTime? jiebActivatedAt;
  final bool jiebQualified;

  bool get isKycConfirmed => kyc == UserVerifyStatus.confirmed;

  bool get jiebRedCheckVerified =>
      jiebActivatedAt != null && jiebQualified;

  /// Other user, can also be used to passed user's attributes into some screen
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
    this.scores,
    required this.showTitle,
    required this.showAge,
    required this.applyStatus,
    this.jbjNo,
    this.kyc = UserVerifyStatus.unknown,
    this.jiebActivatedAt,
    this.jiebQualified = false,
  });

  static Partner fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> userData = json['user'] ?? json;
    final local = userData['phone']?.toString().trim() ?? '';
    final String? phoneLocal = local.isEmpty ? null : local;
    return Partner(
      id: userData['id'],
      username: userData['username'],
      lastname: userData['lastname'] ?? userData['username'],
      title: UserTitle.fromJson(userData['title']),
      dob: userData['dob'],
      registerDate: userData['created_at'],
      email: userData['email'],
      phone: phoneLocal,
      description: userData['des'],
      avatar: userData['photo_url'],
      applyTimestamp: json['timestamp'],
      scores: json['scores'],
      showAge: userData['show_age'] == 1,
      showTitle: userData['show_title'] == 1,
      applyStatus: ApplyStatus.fromFieldName(json['applyStatus']),
      jbjNo: userData['jbjNo'],
      kyc: VerifyStatusX.fromString(userData['kyc']?.toString()),
      jiebActivatedAt: _parseQualifiedTimestamp(
        userData['jieb_activated'] ?? userData['qualified'],
      ),
      jiebQualified: _isTruthyOne(userData['jieb_qualified']),
    );
  }

  static DateTime? _parseQualifiedTimestamp(dynamic raw) {
    if (raw == null) return null;
    if (raw is int) {
      if (raw <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(
        raw < 2000000000 ? raw * 1000 : raw,
      );
    }
    return DateTime.tryParse(raw.toString());
  }

  static bool _isTruthyOne(dynamic raw) {
    return raw == 1 || raw == true || raw == '1' || raw?.toString() == '1';
  }

  static Future<Map<String, dynamic>> fetchPartnerScores(
      BuildContext context, {
        required int id,
      }) async {
    var res = await Api().get(
      path: '/api/review/score/$id',
      queries: {
        'country_code': AppLocalization.currentCountryCode,
      },
    );
    if (res?.success ?? false) {
      return res!.data!;
    } else {
      AppToast.alert(res?.message ?? '');
      return {};
    }
  }

  static Future<Partner?> fetchPartnerById(int id) async {
    var res = await Api().get(
      path: '/api/user',
      queries: {
        'id': id.toString(),
      },
    );
    if (res?.success ?? false) {
      return Partner.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
  static Future<Partner?> fetchPartnerByJbjNo(String jbjNo) async {
    var res = await Api().get(
      path: '/api/user',
      queries: {
        'jbjNo': jbjNo,
      },
    );
    if (res?.success ?? false) {
      return Partner.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<List<dynamic>> getReportReason(
      BuildContext context,
      ) async {
    var res = await Api().get(
      path: '/api/report/reason/user',
    );
    if (res?.success ?? false) {
      return res?.data!['reason'];
    } else {
      AppToast.alert(res?.message ?? '');
      return [];
    }
  }

  static Future<bool> reportUser(
      BuildContext context, {
        required int id,
        String? comment,
        required List<int> reasons,
        List<String>? images,
      }) async {
    try {
      var res = await Api().post(path: '/api/report/user', payload: {
        'id': id,
        'comment': comment,
        'reasons': reasons,
        'images': images,
      });
      if (res?.success ?? false) {
        AppToast.success(res?.message ?? '');
        return true;
      } else {
        AppToast.alert(res?.message ?? '');
        return false;
      }
    } on TimeoutException catch (_) {
      if (context.mounted) AppToast.alert(L10n.of(context)!.timeout);
      return false;
    }
  }
}
