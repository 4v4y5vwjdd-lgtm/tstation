import 'dart:convert';
import 'dart:io';

import '../../../config/definition.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../models/tag.dart';

class NewOrder {
  NewOrder({
    this.title,
    this.price,
    // this.categories,
    this.details,
    this.images,
    this.address,
    this.tags,
  });

  final String? title;
  final double? price;
  // final List<CategoryOption>? categories;
  final String? details;
  final List<File>? images;
  final Address? address;
  final List<Tag>? tags;

  NewOrder copyWith({
    String? title,
    double? price,
    String? details,
    List<File>? images,
    List<Tag>? tags,
    Optional<Address>? address,
  }) {
    return NewOrder(
      title: title ?? this.title,
      price: price ?? this.price,
      details: details ?? this.details,
      images: images ?? this.images,
      tags: tags ?? this.tags,
      address: address == null ? this.address : address.value,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'price': price,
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
        '(title: "$title", price: $price), '
        'details: ${details?.length} word(s), '
        'images: ${images?.length} piece(s), address: ${address.toString()}';
  }
}
