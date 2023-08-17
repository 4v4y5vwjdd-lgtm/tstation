import 'package:flutter/widgets.dart';

import 'package:deal/models/translation.dart';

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
                name: Translation.fromFieldName('name', category))
        ],
        ...[
          for (Map<String, dynamic> category in json['sub_categories'])
            SubCategory(
                id: category['id'],
                name: Translation.fromFieldName('name', category))
        ]
      ],
      thumbUrl: json['thumb'] == null ? null : Uri.tryParse(json['thumb']),
      imageUrls: json['images'] == null
          ? []
          : (json['images'] as List).map((e) => Uri.tryParse(e)).toList(),
      details: json['details'],
      createTime: DateTime.parse(json['created_at']),
    );
  }

  @override
  String toString() {
    return '$runtimeType (id: $id, title: $title, price: $price, '
        'categories: ${categories.toString()}), '
        'thumbUrl: ${thumbUrl.toString()},  imageUrls: ${imageUrls.toString()}, '
        'details: $details, createTime: $createTime';
  }
}
