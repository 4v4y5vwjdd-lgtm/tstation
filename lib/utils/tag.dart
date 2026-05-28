import 'package:flutter/material.dart';

import '../models/tag.dart';

/// 輸入時聯想：僅匹配 [DealTags] 中的 tag
Future<Iterable<Tag>> tagAutoComplete(BuildContext context, String query) async {
  final trimmed = query.trim();
  if (trimmed.isEmpty) return [];
  return Tag.search(trimmed);
}
