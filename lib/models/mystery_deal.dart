import 'dart:convert';
import 'dart:ffi';

import 'translation.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../utils/misc.dart';
import 'partner.dart';
import 'review.dart';
import 'package:flutter/cupertino.dart';

import '../enums/salary_type.dart';
import '../enums/verify_status.dart';

/// 接收mystery响应
@immutable
class MysteryDeal {
  const MysteryDeal({
    required this.id,
    required this.title,
    required this.priceHistory,
    required this.price,
    required this.finalPrice,
    required this.salaryType,
    this.applicantsId,
    this.finalApplicant,
    this.cancelApplicantsId,
    this.details,
    this.statusId,
    this.statusName,
    this.acceptStatusId,
    this.acceptStatusName,
    this.verify,
    this.views,
    this.cancelRecord,
    this.cancelId,
    this.cancelUserId,
    this.owner,
    required this.reviews,
    required this.createTime,
    required this.updateTime,
    required this.completeTime,
    required this.confirmedTime,
    required this.remindedTime,
    required this.startTime,
    required this.cancelTime,
    required this.completedRemarks,
    required this.maxParticipants,
    required this.minServiceDuration,
    required this.applicationsCount,
    required this.hasApplied,
    required this.myApplicantId,
    required this.imageNames,
    required this.imageUrls,
    required this.thumbNames,
    required this.thumbUrls,
  });

  final int id;
  final String title;
  final num price;
  final num finalPrice;
  final List<Map<String, num>> priceHistory;
  final SalaryType salaryType;
  final List<Map<String, num>>? applicantsId;
  final List<Map<String, num>>? cancelApplicantsId;
  final String? details;
  final int? statusId;
  final String? statusName;
  final int? acceptStatusId;
  final String? acceptStatusName;
  final DateTime? remindedTime;
  final VerifyStatus? verify;
  final int? views;
  final List<Map<String, dynamic>>? cancelRecord;
  final int? cancelId;
  final int? cancelUserId;
  final Partner? finalApplicant;
  final Partner? owner;
  final List<Review> reviews;
  final DateTime createTime;
  final DateTime updateTime;
  final DateTime? completeTime;
  final DateTime? confirmedTime;
  final DateTime? startTime;
  final DateTime? cancelTime;
  final String? completedRemarks;
  final int? maxParticipants;
  final int minServiceDuration;
  final int applicationsCount;
  final bool? hasApplied; // 是否申请过
  final int? myApplicantId; // 申请Id
  final List<String>? imageNames;
  final List<Uri?> imageUrls;
  final List<Uri?> thumbUrls;
  final List<String?> thumbNames;

  static MysteryDeal fromJson(Map<String, dynamic> json) {
    return MysteryDeal(
        id: json['id'],
        title: json['title'],
        price: json['price'],
        priceHistory: (json['price_history'] as List)
            .map((e) => Map<String, num>.from(e))
            .toList(),
        finalPrice: json['price_final'],
        applicantsId: json['deal_applicants'] == null || json['deal_applicants'] == []
            ? null
            : (json['deal_applicants'] as List)
                .map((e) => Map<String, num>.from(e))
                .toList(),
        cancelApplicantsId: json['cancel_applications'] == null
            ? null
            : (json['cancel_applications'] as List)
                .map((e) => Map<String, num>.from(e))
                .toList(),
        statusId: json['deal_status_id'] ??
            (json['status'] == null ? null : json['status']['id']),
        acceptStatusId: json['accept_status_id'] ??
            (json['accept_status'] == null
                ? null
                : json['accept_status']['id']),
        acceptStatusName: json['accept_status'] == null
            ? null
            : Translation.fromFieldName('name', json['accept_status'])
                .get(AppLocalization.currentLocale ?? SupportedLocale.en),
        verify: VerifyStatus.fromFieldName(json['verify']),
        views: json['views'],
        cancelRecord: json['cancel_record'] == null
            ? null
            : List<Map<String, dynamic>>.from(
                jsonDecode(json['cancel_record'])),
        cancelId: json['cancel_id'],
        cancelUserId: json['cancel_user_id'],
        owner: json['user'] == null ? null : Partner.fromJson(json),
        finalApplicant: json['final_applicant'] == null
            ? null
            : Partner.fromJson(json['final_applicant']),
        reviews: json['reviews'] != null && (json['reviews'] as List).isNotEmpty
            ? [
                for (var review in json['reviews'] as List)
                  Review.fromJson(review)
              ]
            : [],
        createTime: toUtc(json['created_at']),
        updateTime: toUtc(json['updated_at']),
        completeTime:
            json['completed_at'] != null ? toUtc(json['completed_at']) : null,
        confirmedTime:
            json['confirmed_at'] != null ? toUtc(json['confirmed_at']) : null,
        startTime:
            json['started_at'] != null ? toUtc(json['started_at']) : null,
        cancelTime:
            json['cancelled_at'] != null ? toUtc(json['cancelled_at']) : null,
        remindedTime:
            json['reminded_at'] != null ? toUtc(json['reminded_at']) : null,
        completedRemarks: json['completed_remarks'],
        salaryType: SalaryType.fromId(json['salary_type_id']),
        minServiceDuration: json['min_service_duration'],
        maxParticipants: json['max_participants'],
        applicationsCount: json['applications_count'] ?? 0,
        hasApplied: json['has_applied'],
        myApplicantId: json['my_application_id'],
        thumbNames: json['thumb'] == null || (json['thumb'] as List).isEmpty
            ? []
            : (json['thumb'] as List)
                .map((img) => img['name'].toString())
                .toList(),
        thumbUrls: (json['thumb'] == null || (json['thumb'] as List).isEmpty
            ? []
            : (json['thumb'] as List).map((img) => Uri.parse(img['url'].toString())).toList()),
        imageUrls: json['images'] == null ? [] : (json['images'] as List).map((e) => Uri.parse(e['url'].toString())).toList(),
        // 3. 获取图片名称列表 (PhotoFormField 回显必须)
        imageNames: json['images'] == null ? [] : (json['images'] as List).map((e) => e['name'].toString()).toList());
  }
}
