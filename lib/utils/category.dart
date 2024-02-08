import 'dart:convert';

import '../models/category.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../services/api.dart';

Future<Iterable<Category>> categorySearchAutoComplete(BuildContext context, String query) async {
  return http
      .get(
    Uri.https(
      'app.udealideal.com',
      '/api/category/search/auto-complete',
      {
        'name': query,
      }..removeWhere((key, value) => value == null),
    ),
    headers: Api().defaultHeaders,
  )
      .then((value) {
    var results = (json.decode(value.body)['data']['categories'] as List).cast<Map<String, dynamic>>();
    return results.map(
      (cat) => cat['category_id'] == null ? MainCategory.fromJson(cat) : SubCategory.fromJson(cat),
    );
  });
}
