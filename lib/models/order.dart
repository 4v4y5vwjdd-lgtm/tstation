import 'package:flutter/widgets.dart';

import '../../../enums/order_status.dart';
import '../../../models/translation.dart';
import '../../../utils/toast.dart' as toast;
import '../services/api.dart';

import 'category.dart';
import 'order_address.dart';

/// A dataclass representing table "deals"/deal JSON response.
@immutable
class Order {
  const Order({
    required this.id,
    required this.ownerId,
    required this.ownerUsername,
    required this.title,
    required this.price,
    required this.categories,
    this.address,
    this.details,
    this.statusId,
    this.thumbUrl,
    required this.imageUrls,
    required this.createTime,
    this.nextPageUrl,
  });

  final int id;
  final int ownerId;
  final String ownerUsername;
  final String title;
  final num price;
  final List<Category> categories;
  final OrderAddress? address;
  final String? details;
  final int? statusId;
  final Uri? thumbUrl;
  final List<Uri?> imageUrls;
  final DateTime createTime;
  final String? nextPageUrl;

  static Order fromJson(Map<String, dynamic> json, String? nextPageUrl) {
    return Order(
      id: json['id'],
      ownerId: json['user']['id'],
      ownerUsername: json['user']['username'],
      title: json['title'],
      price: json['price'],
      categories: [
        ...[
          for (Map<String, dynamic> category in json['main_categories'])
            MainCategory(
              id: category['id'],
              name: Translation.fromFieldName('name', category),
            )
        ],
        ...[
          for (Map<String, dynamic> category in json['sub_categories'])
            SubCategory(
              id: category['id'],
              name: Translation.fromFieldName('name', category),
            )
        ]
      ],
      address: json['address'] == null
          ? null
          : OrderAddress.fromJson(json['address']),
      statusId: json['deal_status_id'],
      details: json['details'],
      thumbUrl:
          json['thumb'] == null ? null : Uri.tryParse(json['thumb']['url']),
      imageUrls: json['images'] == null
          ? []
          : (json['images'] as List)
              .map((img) => Uri.tryParse(img['url']))
              .toList(),
      createTime: DateTime.parse(json['created_at']),
      nextPageUrl: nextPageUrl,
    );
  }

  static Future<List<Order>> getDealHistory({
    OrderStatus? status,
    required int page,
    required bool all,
  }) async {
    List<Order> deals = [];
    var res = await Api().post(
      path: '/api/order/record',
      payload: {
        'status': status?.id,
        'page': page,
        'all': all,
      },
      headers: Api().defaultHeaders,
    );
    if (res.success) {
      for (var order in res.data!['deals']['data']) {
        deals.add(Order.fromJson(order, res.data!['deals']['next_page_url']));
      }
      return deals;
    } else {
      toast.alert('無法取得記錄');
      return [];
    }
  }

  static Future<Map<String, dynamic>> getStatusCount() async {
    var res = await Api().get(
      path: '/api/order/count',
      headers: Api().defaultHeaders,
    );
    if (res.success) {
      return res.data!['counts'];
    } else {
      toast.alert('無法取得記錄');
      return {};
    }
  }

  static Future<void> publishDeal({
    required int id,
    required bool undo,
  }) async {
    var res = await Api().get(
      path: '/api/order/publish/$id/${undo ? 1 : 0}',
    );
    if (res.success) {
      if (undo) {
        toast.success('已取消刊登');
      } else {
        toast.success('已成功刊登');
      }
    } else {
      toast.alert('無法更新狀態');
    }
  }

  @override
  String toString() {
    return '$runtimeType (id: $id, title: $title, price: $price, '
        'categories: ${categories.toString()}), '
        'thumbUrl: ${thumbUrl.toString()},  imageUrls: ${imageUrls.toString()}, '
        'details: $details, createTime: $createTime';
  }
}
