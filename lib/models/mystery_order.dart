import 'package:flutter/cupertino.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../enums/mystery_order_status.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../utils/misc.dart';
import 'mystery_payment.dart';
import 'partner.dart';
import 'review.dart';
import 'translation.dart';
import 'user.dart';

/// 用于接收申请信息
@immutable
class MysteryOrder {
  const MysteryOrder(
      {required this.id,
        required this.mysteryId,
        required this.applicantId,
        required this.orderStatus,
        required this.createdAt,
        required this.updatedAt,
        required this.startAt,
        required this.price,
        required this.serviceType,
        required this.applicantType,
        required this.applicantContent,
        required this.applicantRequire,
        required this.applicantCount,
        required this.applicantTime,
        required this.mysteryTitle,
        required this.applicant,
        required this.owner,
        required this.disputeContent,
        required this.completedAt,
        required this.confirmedAt,
        required this.reviews,
        required this.completedRemark,
        required this.isMystery,
        this.evident,
        this.payment,
        this.statusName,
        this.serviceName,
        required this.imageUrls,
        required this.thumbUrls,
        this.reviewedByMe = false,
        this.orderNo});

  final int id;
  final int mysteryId;
  final int applicantId;
  final int? orderStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final DateTime? confirmedAt;
  final DateTime? startAt;
  final String? applicantContent;
  final num price;
  final String? applicantRequire;
  final int serviceType;
  final int applicantType;
  final int applicantTime;
  final int applicantCount;
  final String? mysteryTitle;
  final String? disputeContent;
  final Partner? applicant; // 申请者
  final Partner? owner; // 发布者
  final String? completedRemark;
  final List<Review> reviews;
  final bool isMystery;
  final String? evident;
  final List<Uri?> imageUrls;
  final List<Uri?> thumbUrls;
  final String? statusName;
  final String? serviceName;
  final String? orderNo;

  final bool reviewedByMe;
  final MysteryPayment? payment;

  static MysteryOrder fromJson(Map<String, dynamic> json) {
    // GetIt.I.get<Logger>().i(json);
    return MysteryOrder(
      id: json['id'],
      mysteryId: json['mystery_id'],
      applicantId: json['applicant_id'],
      orderStatus: json['order_status'],
      createdAt:
      json['created_at'] == null ? null : toLocale(json['created_at']),
      updatedAt:
      json['updated_at'] == null ? null : toLocale(json['updated_at']),
      completedAt: json['completed_at'] == null
          ? null
          : toLocale(json['completed_at']),
      confirmedAt: json['confirmed_at'] == null
          ? null
          : toLocale(json['confirmed_at']),
      startAt: json['start_at'] == null ? null : toLocale(json['start_at']),
      price: json['price'],
      serviceType: json['service_type'],
      applicantType: json['applicant_type'],
      applicantContent: json['application_content'],
      applicantRequire: json['application_require'],
      applicantCount: json['applicant_count'],
      applicantTime: json['applicant_time'],
      mysteryTitle: json['mystery'] == null ? null : json['mystery']['title'],
      applicant: json['applicant'] == null
          ? null
          : Partner.fromJson(json['applicant']),
      owner: getOwnerJson(json) == null
          ? null
          : Partner.fromJson(getOwnerJson(json)!),
      completedRemark: json['completed_remark'],
      isMystery:
      json['mystery'] == null ? true : json['mystery']['mystery'] == 1,
      reviews: json['reviews'] != null && (json['reviews'] as List).isNotEmpty
          ? [
        for (var review in json['reviews'] as List)
          Review.fromJson(review)
      ]
          : [],
      evident: json['evident'] != null && (json['evident'] as List).isNotEmpty
          ? (json['evident'] as List)[0]['url'].toString()
          : null,
      imageUrls: getImagesUrl(json, 'images'),
      thumbUrls: getImagesUrl(json, 'thumb'),
      disputeContent: json['dispute_content'],
      reviewedByMe: json['reviewed_by_me'] == true,
      payment:json['completed_payment'] == null ? null :  MysteryPayment.fromJson(json['completed_payment']),
      statusName:   json['status'] == null ? null : Translation.fromFieldName('name', json['status']).get(AppLocalization.currentLocale ?? SupportedLocale.en),
      serviceName:   json['service'] == null ? null : Translation.fromFieldName('name', json['service']).get(AppLocalization.currentLocale ?? SupportedLocale.en),
      orderNo: json['mystery_order_id'],);
  }

  MysteryOrder fillMissingFrom(MysteryOrder other) {
    return MysteryOrder(
      id: id,
      mysteryId: mysteryId,
      applicantId: applicantId,
      orderStatus: orderStatus,
      createdAt: createdAt,
      updatedAt: updatedAt,
      startAt: startAt,
      price: price,
      serviceType: serviceType,
      applicantType: applicantType,
      applicantContent: applicantContent,
      applicantRequire: applicantRequire,
      applicantCount: applicantCount,
      applicantTime: applicantTime,
      mysteryTitle: mysteryTitle ?? other.mysteryTitle,
      applicant: applicant ?? other.applicant,
      owner: owner ?? other.owner,
      disputeContent: disputeContent,
      completedAt: completedAt,
      confirmedAt: confirmedAt ?? other.confirmedAt,
      reviews: reviews,
      completedRemark: completedRemark,
      isMystery: isMystery,
      evident: evident,
      payment: payment,
      imageUrls: imageUrls,
      thumbUrls: thumbUrls,
      reviewedByMe: reviewedByMe,
    );
  }

  static Map<String, dynamic>? getOwnerJson(Map<String, dynamic> json) {
    if (json['mystery'] == null) return null;
    if (json['mystery']['user'] == null) return null;
    return json['mystery']['user'] as Map<String, dynamic>;
  }

  static List<Uri?> getImagesUrl(Map<String, dynamic> json, String key) {
    if (json['mystery'] == null) {
      return [];
    }
    final images = json['mystery'][key];

    if (images == null || images is! List) {
      return [];
    }

    return images.map<Uri?>((dynamic item) {
      if (item is! Map<String, dynamic>) return null;

      final urlStr = item['url'] as String?;
      if (urlStr == null) return null;

      // 可选：验证是否是有效 URI
      try {
        return Uri.parse(urlStr);
      } catch (e) {
        GetIt.instance.get<Logger>().i(e.toString());
        return null; // 或记录日志
      }
    }).toList();
  }
}

extension MysteryOrderApplicantAllRecordStatus on MysteryOrder {
  String applicantAllRecordStatusLabel(BuildContext context) {
    final s = orderStatus;
    if (s == null) return '';
    final status = MysteryOrderStatus.fromId(s);
    if (status == MysteryOrderStatus.rate && reviewedByMe) {
      return L10n.of(context)!.mysteryAwaitPartnerReviewStatus;
    }
    if (status == MysteryOrderStatus.pending) {
      final uid = GetIt.instance.get<User>().id;
      if (uid == null) return status.getLocalizedLabel(context);
      final isPublisher = owner?.id == uid || applicantId != uid;
      if (isPublisher) {
        return L10n.of(context)!.pComplete;
      }
    }
    return statusName ?? status.getLocalizedLabel(context);
  }
}
