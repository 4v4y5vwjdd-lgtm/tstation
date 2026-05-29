import 'dart:convert';

import 'package:flutter/cupertino.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../enums/verify_status.dart';
import '../utils/misc.dart';
import 'partner.dart';
import 'review.dart';
import 'tag.dart';
import 'translation.dart';

/// 接收mystery响应
@immutable
class MysteryDeal {
  const MysteryDeal({
    required this.id,
    required this.title,
    required this.priceHistory,
    required this.price,
    this.doingCount,
    this.transactionsCount,
    this.tags,
    this.details,
    this.statusId,
    required this.isMystery,
    this.verify,
    this.views,
    this.cancelRecord,
    this.owner,
    required this.mysteryId,
    required this.reviews,
    required this.createTime,
    required this.updateTime,
    required this.remindedTime,
    required this.maxParticipants,
    required this.minServiceDuration,
    required this.applicationsCount,
    required this.hasApplied,
    required this.myApplicantId,
    required this.imageNames,
    required this.imageUrls,
    required this.thumbNames,
    required this.thumbUrls,
    this.categoryId,
    this.warningComment,
    this.promote,
    this.statusName,
  });

  final int id;
  final String title;
  final num price;
  final List<Map<String, num>> priceHistory;
  final int? statusId;
  final DateTime? remindedTime;
  final VerifyStatus? verify;
  final int? views;
  final List<Map<String, dynamic>>? cancelRecord;
  final Partner? owner;
  final List<Review> reviews;
  final DateTime createTime;
  final DateTime updateTime;
  final int? maxParticipants;
  final int minServiceDuration;
  final int applicationsCount;
  final bool? hasApplied; // 是否申请过
  final int? myApplicantId; // 申请Id
  final List<String>? imageNames;
  final List<Uri?> imageUrls;
  final List<Uri?> thumbUrls;
  final List<String?> thumbNames;
  final bool isMystery;
  final List<Tag>? tags;
  final String? details;
  final String mysteryId;
  final int? doingCount;
  final int? transactionsCount;
  final int? categoryId;
  final String? warningComment;
  final int? promote;
  final String? statusName;

  bool get mysteryOwnerMustCloseNotUnpublish =>
      (transactionsCount ?? 0) > 0 || (doingCount ?? 0) > 0;

  static MysteryDeal fromJson(Map<String, dynamic> json) {
    return MysteryDeal(
      id: json['id'],
      title: json['title'],
      price: json['price'],
      priceHistory: (json['price_history'] as List)
          .map((e) => Map<String, num>.from(e))
          .toList(),
      statusId: json['status'],
      verify: VerifyStatus.fromFieldName(json['verify']),
      views: json['views'],
      cancelRecord: json['cancel_record'] == null
          ? null
          : List<Map<String, dynamic>>.from(
          jsonDecode(json['cancel_record'])),

      owner: json['user'] == null ? null : Partner.fromJson(json),
      reviews: json['reviews'] != null && (json['reviews'] as List).isNotEmpty
          ? [
        for (var review in json['reviews'] as List)
          Review.fromJson(review)
      ]
          : [],
      createTime: toUtc(json['created_at']),
      updateTime: toUtc(json['updated_at']),
      remindedTime:
      json['reminded_at'] != null ? toUtc(json['reminded_at']) : null,
      minServiceDuration: json['min_service_duration'],
      maxParticipants: json['max_participants'],
      applicationsCount: json['applications_count'] ?? 0,
      hasApplied: json['has_applied'],
      myApplicantId: json['my_application_id'],
      isMystery: json['mystery'] == 1,
      thumbNames: json['thumb'] == null || (json['thumb'] as List).isEmpty
          ? []
          : (json['thumb'] as List)
          .map((img) => img['name'].toString())
          .toList(),
      thumbUrls: (json['thumb'] == null || (json['thumb'] as List).isEmpty
          ? []
          : (json['thumb'] as List).map((img) => Uri.parse(img['url'].toString())).toList()),
      imageUrls: json['images'] == null ? [] : (json['images'] as List).map((e) => Uri.parse(e['url'].toString())).toList(),
      tags: json['tags'] == null || (jsonDecode(json['tags']) as List).isEmpty
          ? []
          : (jsonDecode(json['tags']) as List).map<Tag>((e) => Tag(text: e)).toList(),
      details: json['details'],
      mysteryId: json['mystery_id'],
      doingCount: json['doing_count'],
      transactionsCount: json['transactions_count'] == null
          ? null
          : (json['transactions_count'] is int
          ? json['transactions_count'] as int
          : int.tryParse(json['transactions_count'].toString())),
      // 3. 获取图片名称列表 (PhotoFormField 回显必须)
      imageNames: json['images'] == null ? [] : (json['images'] as List).map((e) => e['name'].toString()).toList(),
      categoryId: json['category_id'] == null ? null : (json['category_id'] as num).toInt(),
      warningComment: json['warning_comment'],
      promote: json['promote'] == null ? null : (json['promote'] as num).toInt(),
      statusName: json['mystery_deal_status'] == null ? null : Translation.fromFieldName('name', json['mystery_deal_status']).get(AppLocalization.currentLocale ?? SupportedLocale.en),
    );
  }
}
