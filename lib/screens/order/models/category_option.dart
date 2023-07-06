import 'package:flutter/widgets.dart';

import '../../../enums/category_type.dart';
import '../../../models/category.dart';
import '../../../models/translation.dart';
import '../../../models/subcategory.dart';

class CategoryOption {
  CategoryOption({required this.id, required this.name, required this.type});

  late final int id;
  late final Translation name;
  late final CategoryType type;

  CategoryOption.fromCategory(Category category) {
    id = category.id;
    name = category.name;
    type = CategoryType.mainCategory;
  }

  CategoryOption.fromSubcategory(Subcategory subcategory) {
    id = subcategory.id;
    name = subcategory.name;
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
      'description': name.en,
      'type': type,
    }.toString();
  }
}
