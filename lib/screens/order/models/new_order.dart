import 'dart:convert';
import 'dart:io';

import 'package:get_it/get_it.dart';

import '../../../config/definition.dart';
import '../../../enums/category_type.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../models/user.dart';
import '../../../widgets/category/components/category_option.dart';

class NewOrder {
  const NewOrder({
    this.title,
    this.price,
    this.categories,
    this.details,
    this.images,
    this.address,
  });

  final String? title;
  final double? price;
  final List<CategoryOption>? categories;
  final String? details;
  final List<File>? images;
  final Address? address;

  NewOrder copyWith({
    String? title,
    double? price,
    List<CategoryOption>? categories,
    String? details,
    List<File>? images,
    Optional<Address>? address,
  }) {
    return NewOrder(
      title: title ?? this.title,
      price: price ?? this.price,
      categories: categories ?? this.categories,
      details: details ?? this.details,
      images: images ?? this.images,
      address: address == null ? this.address : address.value,
    );
  }

  Map<String, dynamic> toJson() {
    User user = GetIt.instance.get<User>();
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
      'images': images?.map((e) => base64Encode((e.readAsBytesSync()))).toList(),
      'address': address?.toJson(),
      'country_code': AppLocalization.countryMap[user.phoneCountryCode],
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
