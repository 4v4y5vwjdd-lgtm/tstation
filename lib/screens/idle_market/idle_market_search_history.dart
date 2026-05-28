import 'dart:convert';

import 'package:get_it/get_it.dart';

import '../../models/user.dart';
import '../../services/local_storage.dart';

/// 闲置搜寻 — 最近搜索本地存储（按登录用户隔离）。
class IdleMarketSearchHistory {
  IdleMarketSearchHistory._();

  static const String storageKey = 'idle_market_search_recent';
  static const int maxCount = 10;

  static String _scopedKey(User user) {
    if (user.isLoggedIn && user.id != null) {
      return '${storageKey}_${user.id}';
    }
    return '${storageKey}_guest';
  }

  static Future<List<String>> loadRecent(LocalStorage storage) async {
    final user = GetIt.instance.get<User>();
    return _loadPersisted(storage, _scopedKey(user));
  }

  /// 按关键字过滤最近搜索（空关键字返回全部）。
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
    final user = GetIt.instance.get<User>();
    final key = _scopedKey(user);
    final list = await _loadPersisted(storage, key);
    list.removeWhere((e) => e == q);
    list.insert(0, q);
    final trimmed =
    list.length > maxCount ? list.sublist(0, maxCount) : list;
    await storage.write(key: key, value: jsonEncode(trimmed));
  }

  static Future<void> clearRecent(LocalStorage storage) async {
    final user = GetIt.instance.get<User>();
    await storage.write(
      key: _scopedKey(user),
      value: jsonEncode(<String>[]),
    );
  }

  static Future<List<String>> _loadPersisted(
      LocalStorage storage,
      String key,
      ) async {
    var raw = await storage.read(key: key);
    if (raw == null || raw.isEmpty) {
      if (key != storageKey) {
        final legacy = await storage.read(key: storageKey);
        if (legacy != null && legacy.isNotEmpty) {
          await storage.write(key: key, value: legacy);
          await storage.delete(key: storageKey);
          raw = legacy;
        }
      }
      if (raw == null || raw.isEmpty) {
        return [];
      }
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
