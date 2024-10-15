import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:http/http.dart' as http;

import '../config/definition.dart';
import '../models/tag.dart';
import '../services/api.dart';

/// Search for tags
Future<Iterable<Tag>> tagAutoComplete(BuildContext context, String query) async {
  if (query == '' || query.isEmpty) return [];
  return http
      .get(
    Uri.https(
      AppConnectivity.appHost,
      '/api/tag/search',
      {
        'tag': query,
      }..removeWhere((key, value) => value == null),
    ),
    headers: Api().defaultHeaders,
  )
      .then((value) {
    var results = (json.decode(value.body)['data']['tags'] as List).cast<Map<String, dynamic>>();
    return results.map(
      (tag) => Tag.fromJson(tag),
    );
  });
}
