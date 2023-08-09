import 'package:flutter/widgets.dart';

import 'package:deal/models/translation.dart';

import 'category.dart';

@immutable
class Order {
  const Order({
    required this.id,
    required this.title,
    required this.price,
    required this.categories,
    this.details,
    required this.createTime,
  });

  final int id;
  final String title;
  final num price;
  final List<Category> categories;
  final String? details;
  final DateTime createTime;

  static Order fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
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
      details: json['details'],
      createTime: DateTime.parse(json['created_at']),
    );
  }

  @override
  String toString() {
    return '$runtimeType (id: $id, title: $title, price: $price, '
        'categories: ${categories.toString()}), details: $details, createTime: $createTime';
  }
}
