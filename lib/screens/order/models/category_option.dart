import 'package:flutter/foundation.dart' as foundation;

import '../../../enums/category_type.dart';
import '../../../models/category.dart';
import '../../../models/description.dart';
import '../../../models/subcategory.dart';

class CategoryOption {
  CategoryOption(
      {required this.id, required this.description, required this.type});

  late final int id;
  late final Description description;
  late final CategoryType type;

  CategoryOption.fromCategory(Category category) {
    id = category.id;
    description = category.description;
    type = CategoryType.mainCategory;
  }

  CategoryOption.fromSubcategory(Subcategory subcategory) {
    id = subcategory.id;
    description = subcategory.description;
    type = CategoryType.subCategory;
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is CategoryOption && other.id == id && other.type == type;
  }

  @override
  int get hashCode => Object.hash(id, type);

  @override
  String toString() {
    return {
      'id': id,
      'description': description.en,
      'type': type,
    }.toString();
  }
}
