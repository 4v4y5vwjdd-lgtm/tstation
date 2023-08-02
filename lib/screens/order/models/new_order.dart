import 'dart:convert';
import 'dart:io';

import '../../../models/map_address.dart';
import '../../../widgets/category/components/category_option.dart';

class NewOrder {
  const NewOrder(
      {this.title,
      this.price,
      this.categories,
      this.details,
      this.images,
      this.address,
      this.radius});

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

  bool isPage1Filled() {
    return [title, price, categories, details, images]
        // ignore: prefer_void_to_null
        .whereType<Null>()
        .isEmpty;
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'price': price,
      'categories': categories?.map((e) => e.id).toList(),
      'details': details,
      'images':
          images?.map((e) => base64Encode((e.readAsBytesSync()))).toList(),
      'address': address?.toJson(),
      'radius': radius,
    };
  }

  @override
  String toString() {
    return toJson().toString();
  }
}
