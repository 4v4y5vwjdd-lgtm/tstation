import 'package:flutter/material.dart';

import '../enums/category_type.dart';
import '../services/api.dart';

import 'translation.dart';

abstract class Category {
  Category({required this.id, required this.name});

  final int id;
  final Translation name;

  CategoryType get type;

  static Future<Category?>? fromTypeId(
    CategoryType type,
    int id,
    BuildContext context,
  ) {
    return Api()
        .get(
      context: context,
      path: '/api/category/${type.queryText}/$id',
    )
        ?.then((res) {
      if (res.data![type.queryText] == null) {
        return null;
      }

      switch (type) {
        case CategoryType.mainCategory:
          return MainCategory.fromJson(res.data![type.queryText]);
        case CategoryType.subCategory:
          return SubCategory.fromJson(res.data![type.queryText]);
      }
    }).onError((error, stackTrace) => null);
  }

  static Category fromJson(Map<String, dynamic> json) {
    if (json['category_id'] != null) {
      return MainCategory.fromJson(json);
    } else {
      return SubCategory.fromJson(json);
    }
  }
}

class MainCategory extends Category {
  MainCategory({
    required super.id,
    required super.name,
    this.subcategories,
  });

  final List<SubCategory>? subcategories;

  @override
  CategoryType get type => CategoryType.mainCategory;

  static MainCategory fromJson(Map<String, dynamic> json) {
    if (json['id'] == null) {
      throw const FormatException('Key \'id\' does not exists in the json or it contains a Null value.');
    }

    return MainCategory(
      id: json['id'],
      name: Translation.fromFieldName('name', json),
      subcategories: json['subcategories'] == null
          ? null
          : ((json['subcategories']!) as List).map((e) => SubCategory.fromJson(e)).toList(),
    );
  }

  static Future<List<MainCategory>> fetch(
    BuildContext context,
  ) async {
    var response = await Api().get(context: context, path: '/api/category');
    return (response?.data!['category'] as List).map((e) => MainCategory.fromJson(e)).toList();
  }

  @override
  String toString() {
    return '$runtimeType (id: $id, name: ${name.en}, subcategories: $subcategories)';
  }
}

class SubCategory extends Category {
  SubCategory({
    required super.id,
    required super.name,
    this.categoryId,
  });

  final int? categoryId;

  @override
  CategoryType get type => CategoryType.subCategory;

  static SubCategory fromJson(Map<String, dynamic> json) {
    if (json['id'] == null) {
      throw const FormatException('Key \'id\' does not exists in the json or it contains a Null value.');
    }

    return SubCategory(
      id: json['id'],
      name: Translation.fromFieldName('name', json),
      categoryId: json['category_id'],
    );
  }

  @override
  String toString() {
    return '$runtimeType (id: $id, name: ${name.en}, categoryId: $categoryId)';
  }
}
