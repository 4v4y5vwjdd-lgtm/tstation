import 'dart:convert';

import '../services/local_storage.dart';

/// 时间交易 / 任务搜索 — 最近搜索本地存储。
class MarketSearchHistory {
  MarketSearchHistory._();

  static const String storageKey = 'market_search_recent';
  static const int maxCount = 10;

  static Future<List<String>> loadRecent(LocalStorage storage) async {
    return _loadPersisted(storage);
  }

  static List<String> filter(List<String> recent, String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return recent;
    return recent
        .where((keyword) => keyword.toLowerCase().contains(q))
        .toList();
  }

  static Future<void> addRecent(LocalStorage storage, String keyword) async {
    final q = keyword.trim();
    if (q.isEmpty) return;
    final list = await _loadPersisted(storage);
    list.removeWhere((e) => e == q);
    list.insert(0, q);
    final trimmed =
        list.length > maxCount ? list.sublist(0, maxCount) : list;
    await storage.write(key: storageKey, value: jsonEncode(trimmed));
  }

  static Future<void> clearRecent(LocalStorage storage) async {
    await storage.write(key: storageKey, value: jsonEncode(<String>[]));
  }

  static Future<List<String>> _loadPersisted(LocalStorage storage) async {
    final raw = await storage.read(key: storageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }
}
