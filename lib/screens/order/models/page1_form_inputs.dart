import 'package:flutter/material.dart';

import 'category_option.dart';

class Page1FormInputs {
  Page1FormInputs({
    required this.title,
    required this.price,
    this.categories,
    this.content = '',
    this.images,
  });

  final String title;
  final double price;
  final List<CategoryOption>? categories;
  final String? content;
  final List<Image>? images;
}
