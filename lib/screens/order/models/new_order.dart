import 'package:flutter/widgets.dart';

import 'category_option.dart';

class NewOrder {
  const NewOrder(
      {this.title, this.price, this.categories, this.content, this.images});

  final String? title;
  final double? price;
  final List<CategoryOption>? categories;
  final String? content;
  final List<Image>? images;

  NewOrder copyWith({
    String? title,
    double? price,
    List<CategoryOption>? categories,
    String? content,
    List<Image>? images,
  }) {
    return NewOrder(
      title: title ?? this.title,
      price: price ?? this.price,
      categories: categories ?? this.categories,
      content: content ?? this.content,
      images: images ?? this.images,
    );
  }

  bool isPage1Filled() {
    return [title, price, categories, content, images]
        // ignore: prefer_void_to_null
        .whereType<Null>()
        .isEmpty;
  }

  @override
  String toString() {
    return {
      'title': title,
      'price': price,
      'categories': categories,
      'content': content,
      'images': images,
    }.toString();
  }
}
