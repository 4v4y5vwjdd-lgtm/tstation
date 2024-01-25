import 'package:flutter/material.dart';

import '../services/api.dart';

import '../utils/toast.dart';
import 'order.dart';
import 'paginated_data.dart';

class Review {
  final int id;
  final int dealId;
  final int reviewerId;
  final String reviewerName;
  final int recipientId;
  final String? rating;
  final List<int>? criteria;
  final String? description;
  final DateTime createTime;
  final DateTime updateTime;

  Review({
    required this.id,
    required this.dealId,
    required this.reviewerId,
    required this.reviewerName,
    required this.recipientId,
    required this.rating,
    required this.criteria,
    required this.description,
    required this.createTime,
    required this.updateTime,
  });

  static Review fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      dealId: json['deal_id'],
      reviewerId: json['reviewer_id'],
      reviewerName: json['reviewer_name'],
      recipientId: json['recipient_id'],
      rating: json['rating'],
      criteria: [json['criteria1'], json['criteria2'], json['criteria3'], json['criteria4']],
      description: json['des'],
      createTime: DateTime.parse(json['created_at']),
      updateTime: DateTime.parse(json['updated_at']),
    );
  }

  static Future<PaginatedData<List<Review>>?> fetchPartnerReviews(
    BuildContext context, {
    required int userId,
    required bool isPost,
    Map<String, String?>? query,
  }) async {
    var res = await Api().get(
      path: '/api/review/${isPost ? 'post' : 'do'}/$userId',
      queries: query,
    );

    if (res == null) {
      return null;
    }
    return PaginatedData.fromDealResponse(
      res.data!['reviews'],
      [for (var review in res.data!['reviews']['data']) Review.fromJson(review)],
    );
  }

  static Future<Review?> checkUnpublishedReview(BuildContext context) async {
    var res = await Api().get(
      path: '/api/review/check-unpublished',
    );

    if (res?.success ?? false) {
      if (res?.data?['review'] != null) {
        return Review.fromJson(res!.data!['review']);
      } else {
        return null;
      }
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<Map<String, List<dynamic>>> getCriteria(
    BuildContext context,
  ) async {
    var res = await Api().get(
      path: '/api/review/criteria',
    );
    if (res?.success ?? false) {
      return {
        'post': res?.data!['post'],
        'do': res?.data!['do'],
      };
    } else {
      AppToast.alert(res?.message ?? '');
      return {};
    }
  }

  Future<Order?> deal(BuildContext context) async {
    return (await Order.getDealById(context: context, ids: dealId));
  }
}
