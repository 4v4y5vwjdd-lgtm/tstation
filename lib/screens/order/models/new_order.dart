import 'dart:convert';
import 'dart:io';

import 'package:deal/enums/category_type.dart';

import '../../../models/map_address.dart';
import '../../../widgets/category/components/category_option.dart';

class NewOrder {
  const NewOrder({
    this.title,
    this.price,
    this.categories,
    this.details,
    this.images,
    this.address,
    this.radius,
  });

  final String? title;
  final double? price;
  final List<CategoryOption>? categories;
  final String? details;
  final List<File>? images;
  final OrderAddress? address;
  final int? radius;

  NewOrder copyWith({
    String? title,
    double? price,
    List<CategoryOption>? categories,
    String? details,
    List<File>? images,
    OrderAddress? address,
    int? radius,
  }) {
    return NewOrder(
      title: title ?? this.title,
      price: price ?? this.price,
      categories: categories ?? this.categories,
      details: details ?? this.details,
      images: images ?? this.images,
      address: address ?? this.address,
      radius: radius ?? this.radius,
    );
  }

  Map<String, dynamic> toJson() {
    var categories_ = {'main_category': [], 'sub_category': []};
    for (CategoryOption cat in categories ?? []) {
      if (cat.type == CategoryType.mainCategory) {
        categories_['main_category']?.add(cat.id);
      } else {
        categories_['sub_category']?.add(cat.id);
      }
    }

    return {
      'title': title,
      'price': price,
      'categories': json.encode(categories_),
      'details': details,
      'images':
          images?.map((e) => base64Encode((e.readAsBytesSync()))).toList(),
      'address': address?.toJson(),
      'radius': radius,
    };
  }

  @override
  String toString() {
    return '$runtimeType (title: $title, price: $price, category: ${categories.toString()})'
        'images: x${images?.length}, address: ${address.toString()}, radius: $radius';
  }
}
