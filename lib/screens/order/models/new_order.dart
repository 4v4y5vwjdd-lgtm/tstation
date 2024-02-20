import 'dart:convert';
import 'dart:io';

import '../../../config/definition.dart';
import '../../../enums/category_type.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../models/tag.dart';
import '../../../widgets/category/components/category_option.dart';

class NewOrder {
  NewOrder({
    this.title,
    this.price,
    this.categories,
    this.details,
    this.images,
    this.address,
    this.tags,
  });

  final String? title;
  final double? price;
  final List<CategoryOption>? categories;
  final String? details;
  final List<File>? images;
  final Address? address;
  final List<Tag>? tags;

  NewOrder copyWith({
    String? title,
    double? price,
    List<CategoryOption>? categories,
    String? details,
    List<File>? images,
    List<Tag>? tags,
    Optional<Address>? address,
  }) {
    return NewOrder(
      title: title ?? this.title,
      price: price ?? this.price,
      categories: categories ?? this.categories,
      details: details ?? this.details,
      images: images ?? this.images,
      tags: tags ?? this.tags,
      address: address == null ? this.address : address.value,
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
      'categories': categories_,
      'details': details,
      'tags': tags?.map((e) => e.text).toList(),
      'images': images?.map((e) => base64Encode((e.readAsBytesSync()))).toList(),
      'address': address?.toJson(),
      'country_code': AppLocalization.currentCountryCode,
    };
  }

  @override
  String toString() {
    return '$runtimeType '
        '(title: "$title", price: $price, category: ${categories.toString()}), '
        'details: ${details?.length} word(s), '
        'images: ${images?.length} piece(s), address: ${address.toString()}';
  }
}
