import 'dart:convert';
import 'dart:io';

import '../../../config/definition.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../models/tag.dart';

/// Temp order when creating
class NewOrder {
  NewOrder({
    this.title,
    this.price,
    this.details,
    this.images,
    this.address,
    this.tags,
    this.categoryId,
    this.speed,
    this.continuous,
  });

  final String? title;
  final double? price;
  final String? details;
  final List<File>? images;
  final Address? address;
  final List<Tag>? tags;
  final int? categoryId;
  final int? speed;
  final bool? continuous;

  NewOrder copyWith({
    String? title,
    double? price,
    String? details,
    List<File>? images,
    List<Tag>? tags,
    Optional<Address>? address,
    int? categoryId,
    int? speed,
    bool? continuous,
  }) {
    return NewOrder(
      title: title ?? this.title,
      price: price ?? this.price,
      details: details ?? this.details,
      images: images ?? this.images,
      tags: tags ?? this.tags,
      address: address == null ? this.address : address.value,
      categoryId: categoryId ?? this.categoryId,
      speed: speed ?? this.speed,
      continuous: continuous ?? this.continuous,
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
      'category_id': categoryId,
      'speed': speed,
      'continuous': continuous,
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
