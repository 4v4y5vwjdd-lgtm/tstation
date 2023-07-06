import '../enums/category_type.dart';
import 'translation.dart';

class Subcategory {
  Subcategory({required this.id, this.categoryId, required this.name});

  Subcategory.fromJson(Map<String, dynamic> json) {
    id = json['id'] ??
        (throw const FormatException(
            'Key \'id\' does not exists in the json or it contains a Null value.'));
    categoryId = json['category_id'];
    name = Translation.fromFieldName('name', json);
  }

  late final int id;
  late final int? categoryId;
  late final Translation name;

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
