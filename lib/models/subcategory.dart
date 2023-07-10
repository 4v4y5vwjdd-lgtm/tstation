import '../enums/category_type.dart';

import 'translation.dart';

class Subcategory {
  const Subcategory({required this.id, this.categoryId, required this.name});

  static Subcategory fromJson(Map<String, dynamic> json) {
    if (json['id'] == null) {
      throw const FormatException(
          'Key \'id\' does not exists in the json or it contains a Null value.');
    }

    return Subcategory(
      id: json['id'],
      categoryId: json['category_id'],
      name: Translation.fromFieldName('name', json),
    );
  }

  final int id;
  final int? categoryId;
  final Translation name;

  CategoryType get type => CategoryType.subCategory;

  // static Future<List<Subcategory>> fetch() async {
  //   var response = await Api().get(path: 'category');
  //   return (response.data['category'] as List<Map<String, dynamic>>)
  //       .map((e) => Subcategory.fromJson(json))
  //       .toList();
  // }

  @override
  String toString() {
    return {
      'id': id,
      'categoryId': categoryId,
      'description': name.en,
    }.toString();
  }
}
