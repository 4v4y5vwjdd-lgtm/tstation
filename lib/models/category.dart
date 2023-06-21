import '../enums/category_type.dart';
import '../models/description.dart';
import '../services/api.dart';
import 'subcategory.dart';

class Category {
  Category({required this.id, required this.description, this.subcategories});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'] ??
        (throw const FormatException(
            'Key \'id\' does not exists in the json or it contains a Null value.'));
    description = Description.fromJson(json);
    subcategories = (json['subcategories'] as List)
        .map((e) => Subcategory.fromJson(e))
        .toList();
  }

  late final int id;
  late final Description description;
  late final List<Subcategory>? subcategories;

  CategoryType get type => CategoryType.mainCategory;

  static Future<List<Category>> fetch() async {
    var response = await Api().get(path: '/api/category');
    return (response.data!['category'] as List)
        .map((e) => Category.fromJson(e))
        .toList();
  }

  @override
  String toString() {
    return {
      'id': id,
      'description': description.en,
      'subcategories': subcategories
    }.toString();
  }
}
