import 'package:deal/enums/order_status.dart';
import 'package:flutter/widgets.dart';

import 'package:deal/models/translation.dart';

import '../services/api.dart';
import 'category.dart';

@immutable
class Order {
  const Order({
    required this.id,
    required this.ownerId,
    required this.ownerUsername,
    required this.title,
    required this.price,
    required this.categories,
    required this.address,
    this.statusId,
    this.thumbUrl,
    required this.imageUrls,
    this.details,
    required this.createTime,
  });

  final int id;
  final int ownerId;
  final String ownerUsername;
  final String title;
  final num price;
  final List<Category> categories;
  final String? details;
  final Uri? thumbUrl;
  final List<Uri?> imageUrls;
  final DateTime createTime;
  final int? statusId;
  final Map<String, dynamic> address;

  static Order fromJson(Map<String, dynamic> json) {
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
      address: json['address'],
      statusId: json['deal_status_id'],
      thumbUrl: json['thumb'] == null ? null : Uri.tryParse(json['thumb']),
      imageUrls: json['images'] == null
          ? []
          : (json['images'] as List).map((e) => Uri.tryParse(e)).toList(),
      details: json['details'],
      createTime: DateTime.parse(json['created_at']),
    );
  }

  static Future<List<Order>> getDealHistory(
    OrderStatus? status, {
    required bool all,
  }) async {
    List<Order> deals = [];
    var res = await Api().post(
      path: '/api/order/record',
      payload: {'all': all},
      headers: Api().defaultHeaders,
    );
    if (res.success) {
      for (var order in res.data!['deals']) {
        // print('api: $order');
        if (all) {
          deals.add(Order.fromJson(order));
        } else {
          if (order['deal_status_id'] == status!.id) {
            deals.add(Order.fromJson(order));
          }
        }
      }
      return deals;
    }
    return [];
  }

  @override
  String toString() {
    return '$runtimeType (id: $id, title: $title, price: $price, '
        'categories: ${categories.toString()}), '
        'thumbUrl: ${thumbUrl.toString()},  imageUrls: ${imageUrls.toString()}, '
        'details: $details, createTime: $createTime';
  }
}
