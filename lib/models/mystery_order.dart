import 'package:flutter/cupertino.dart';

import '../utils/misc.dart';
import 'partner.dart';
import 'review.dart';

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
      required this.reviews,
      required this.completedRemark,
        required this.isMystery,});

  final int id;
  final int mysteryId;
  final int applicantId;
  final int? orderStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? completedAt;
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

  static MysteryOrder fromJson(Map<String, dynamic> json) {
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
        isMystery: json['mystery']['mystery'] == 1,
        reviews: json['reviews'] != null && (json['reviews'] as List).isNotEmpty
            ? [
                for (var review in json['reviews'] as List)
                  Review.fromJson(review)
              ]
            : [],
        disputeContent: json['dispute_content']);
  }

  static Map<String, dynamic>? getOwnerJson(Map<String, dynamic> json) {
    if (json['mystery'] == null) return null;
    if (json['mystery']['user'] == null) return null;
    return json['mystery'];
  }

  MysteryOrder copyWith({
    int? status,
    // 如果需要修改其他字段也可以加在这里
  }) {
    return MysteryOrder(
        id: id,
        mysteryId: mysteryId,
        applicantId: applicantId,
        orderStatus: status ?? orderStatus,
        createdAt: createdAt,
        updatedAt: updatedAt,
        applicantContent: applicantContent,
        price: price,
        applicantRequire: applicantRequire,
        serviceType: serviceType,
        applicantType: applicantType,
        applicantTime: applicantTime,
        applicantCount: applicantCount,
        mysteryTitle: mysteryTitle,
        owner: owner,
        disputeContent: disputeContent,
        completedAt: completedAt,
        applicant: applicant,
        reviews: reviews,
        isMystery: isMystery,
        completedRemark: completedRemark // 如果传入了新状态就用新的，否则用旧的
        );
  }
}
