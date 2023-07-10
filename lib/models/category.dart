import '../enums/category_type.dart';
import '../services/api.dart';

import 'subcategory.dart';
import 'translation.dart';

class Category {
  const Category({required this.id, required this.name, this.subcategories});

  static Category fromJson(Map<String, dynamic> json) {
    if (json['id'] == null) {
      throw const FormatException(
          'Key \'id\' does not exists in the json or it contains a Null value.');
    }

    return Category(
      id: json['id'],
      name: Translation.fromFieldName('name', json),
      subcategories: (json['subcategories'] as List)
          .map((e) => Subcategory.fromJson(e))
          .toList(),
    );
  }

  final int id;
  final Translation name;
  final List<Subcategory>? subcategories;

  CategoryType get type => CategoryType.mainCategory;

  static Future<List<Category>> fetch() async {
    var response = await Api().get(path: '/api/category');
    return (response.data!['category'] as List)
        .map((e) => Category.fromJson(e))
        .toList();
  }

  @override
  String toString() {
    return {'id': id, 'description': name.en, 'subcategories': subcategories}
        .toString();
  }
}
