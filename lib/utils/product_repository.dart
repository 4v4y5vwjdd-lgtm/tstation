import 'dart:convert';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:requests/requests.dart';

import '../config/definition.dart' show Global;
import '../models/idle/product_image_model.dart';
import '../models/idle/product_model.dart';
import '../enums/sorting_order.dart';
import '../models/paginated_data.dart';
import '../services/api.dart';
import 'toast.dart';

/// 闲置物品列表行（首页 / 搜索列表共用）。
typedef IdleMarketItem = ({
int id,
String title,
num price,
List<String> imageUrls,
DateTime publishedAt,
});

/// 我的物品各状态数量（对应 counts.selling / sold / off）。
typedef IdleMineStatusCounts = ({
int selling,
int sold,
int off,
});

/// 闲置物品详情。
/*
typedef IdleMarketProductDetail = ({
int id,
String title,
num price,
String description,
String contact,
List<String> imageUrls,
DateTime publishedAt,
});
*/

List<String> _parseIdleMarketImageUrls(dynamic raw) {
  if (raw is! List) return [];
  final urls = <String>[];
  for (final entry in raw) {
    if (entry is String && entry.isNotEmpty) {
      urls.add(entry);
    } else if (entry is Map) {
      final thumb = entry['thumbnail_url']?.toString();
      final url = entry['url']?.toString();
      if (thumb != null && thumb.isNotEmpty) {
        urls.add(thumb);
      } else if (url != null && url.isNotEmpty) {
        urls.add(url);
      }
    }
  }
  return urls;
}

IdleMarketItem idleMarketItemFromJson(Map<String, dynamic> json) {
  final publishedRaw = json['published_at'];
  DateTime publishedAt = DateTime.now();
  if (publishedRaw is String) {
    publishedAt = DateTime.tryParse(publishedRaw) ?? publishedAt;
  }

  final priceRaw = json['price'];
  final price = priceRaw is num ? priceRaw : (num.tryParse('$priceRaw') ?? 0);

  final images = _parseIdleMarketImageUrls(json['image_urls'] ?? json['images']);

  return (
  id: (json['id'] as num?)?.toInt() ?? 0,
  title: json['title']?.toString() ?? '',
  price: price,
  imageUrls: images,
  publishedAt: publishedAt,
  );
}

/// 闲置物品 API（`/api/idle/product`）。
class ProductRepository {
  static const _feedPath = '/api/idle/product';
  static const _searchPath = '/api/idle/product/search';
  static const _minePath = '/api/idle/product/mine';
  static const _mineCountsPath = '/api/idle/product/mine/counts';
  static const _deletePath = '/api/idle/product/destroy';

  /// 首页信息流。
  static Future<PaginatedData<List<IdleMarketItem>>?> listFeed({
    required int page,
    int? limit,
  }) {
    return _fetchProductPages(
      path: _feedPath,
      page: page,
      limit: limit,
      parseRow: idleMarketItemFromJson,
    );
  }

  /// 物品详情。
  static Future<ProductModel?> fetchDetail(int id) async {
    final res = await Api().get(path: '$_feedPath/$id');
    if (res?.success ?? false) {
      final product = res!.data!['product'];
      if (product is Map) {
        final json = Map<String, dynamic>.from(product);
        return ProductModel.fromJson(json);
      }
      return null;
    }
    AppToast.alert(res?.message ?? '');
    return null;
  }
  static Future<ProductModel?> fetchDetailByProductId(String productId) async {
    final res = await Api().get(path: '$_feedPath/sn/$productId');
    if (res?.success ?? false) {
      final product = res!.data!['product'];
      if (product is Map) {
        final json = Map<String, dynamic>.from(product);
        return ProductModel.fromJson(json);
      }
      return null;
    }
    AppToast.alert(res?.message ?? '');
    return null;
  }

  /// 我的物品各状态数量
  static Future<IdleMineStatusCounts?> fetchMineCounts({int? userId}) async {
    final queries = userId != null ? {'user_id': userId.toString()} : null;
    final res = await Api().get(path: _mineCountsPath, queries:  queries);
    if (res?.success ?? false) {
      final counts = res!.data!['counts'];
      if (counts is Map) {
        final map = Map<String, dynamic>.from(counts);
        int countOf(String key) {
          final v = map[key];
          if (v is int) return v;
          if (v is num) return v.toInt();
          return int.tryParse('$v') ?? 0;
        }

        return (
        selling: countOf('selling'),
        sold: countOf('sold'),
        off: countOf('off'),
        );
      }
      return null;
    }
    AppToast.alert(res?.message ?? '');
    return null;
  }

  /// 变更我的物品状态：0 发布中，1 已售出，2 已下架。
  static Future<ProductModel?> updateStatus({
    required int productId,
    required int status,
  }) async {
    final res = await Api().post(
      path: '$_feedPath/$productId/status',
      payload: {'status': status},
    );
    if (res?.success ?? false) {
      final product = res!.data!['product'];
      if (product is Map) {
        return ProductModel.fromJson(Map<String, dynamic>.from(product));
      }
      return null;
    }
    AppToast.alert(res?.message ?? '');
    return null;
  }

  /// 我的物品列表
  static Future<PaginatedData<List<ProductModel>>?> fetchMine({
    required int status,
    required int page,
    int? limit,
    int? userId,
  }) {
    return _fetchProductPages(
      path: _minePath,
      page: page,
      limit: limit,
      status: status,
      parseRow: ProductModel.fromJson,
      userId: userId,
    );
  }

  /// 关键词 / 分类搜索。
  static Future<PaginatedData<List<IdleMarketItem>>?> search({
    required int page,
    String keywords = '',
    int? categoryId,
    int? limit,
    SortingOrder sortPrice = SortingOrder.none,
    SortingOrder sortTime = SortingOrder.none,
    bool? sellerKycVerified,
    Set<int> conditions = const {},
  }) {
    final trimmed = keywords.trim();
    return _fetchProductPages(
      path: _searchPath,
      page: page,
      limit: limit,
      keywords: trimmed.isEmpty ? null : trimmed,
      categoryId: categoryId,
      sortPrice: sortPrice,
      sortTime: sortTime,
      sellerKycVerified: sellerKycVerified,
      conditions: conditions,
      parseRow: idleMarketItemFromJson,
    );
  }

  static Future<PaginatedData<List<T>>?> _fetchProductPages<T>({
    required String path,
    required int page,
    int? limit,
    String? keywords,
    int? categoryId,
    int? status,
    SortingOrder sortPrice = SortingOrder.none,
    SortingOrder sortTime = SortingOrder.none,
    bool? sellerKycVerified,
    Set<int> conditions = const {},
    int? userId,
    required T Function(Map<String, dynamic> json) parseRow,
  }) async {
    final conditionCsv = conditions.isEmpty
        ? null
        : (conditions.toList()..sort()).join(',');
    final queries = <String, String?>{
      'page': page.toString(),
      'random_seed': Global.globalIdleProductSeed.toString(),
      if (limit != null) 'limit': limit.toString(),
      if (keywords != null && keywords.isNotEmpty) 'keywords': keywords,
      if (categoryId != null) 'category_id': categoryId.toString(),
      if (status != null) 'status': status.toString(),
      if (sortPrice != SortingOrder.none) 'sort_price': sortPrice.queryText,
      if (sortTime != SortingOrder.none) 'sort_time': sortTime.queryText,
      if (sellerKycVerified != null)
        'seller_kyc': sellerKycVerified ? '1' : '0',
      if (conditionCsv != null && conditionCsv.isNotEmpty)
        'conditions': conditionCsv,
      if(userId != null) 'user_id': userId.toString(),
    };

    final res = await Api().get(path: path, queries: queries);
    if (res?.success ?? false) {
      final products = res!.data!['products'];
      if (products is! Map<String, dynamic>) {
        return null;
      }
      final pagination = Map<String, dynamic>.from(products);
      final data = pagination['data'];
      final rows = <T>[];
      if (data is List) {
        for (final item in data) {
          if (item is Map) {
            rows.add(parseRow(Map<String, dynamic>.from(item)));
          }
        }
      }
      return PaginatedData.fromDealResponse(pagination, rows);
    }

    AppToast.alert(res?.message ?? '');
    return null;
  }

  static Future<bool> delete(int productId) async {
    final res = await Api().post(path: '$_deletePath/$productId');
    if (res?.success ?? false) {
      return true;
    }
    AppToast.alert(res?.message ?? '');
    return false;
  }

  static Future<List<ProductModel>?> batchUpdateStatus({
    required List<int> productIds,
    required int status,
  }) async {
    try {
      final response = await Api().post(path: 'api/idle/product/batch-update-status', payload: {
        'ids': productIds,
        'status': status,
      });

      if (response?.success ?? false) {
        final List list = response!.data!['products'] ?? [];
        return list.map((e) => ProductModel.fromJson(e)).toList();
      }
    } catch (e) {
      debugPrint('批量修改状态网络请求失败: $e');
    }
    return null;
  }

  static Future<bool> batchDelete({required List<int> productIds}) async {
    if (productIds.isEmpty) return false;
    final res = await Api().post(
      path: 'api/idle/product/batch-destroy',
      payload: {
        'ids': productIds,
      },
    );

    if (res?.success ?? false) {
      return true;
    }

    AppToast.alert(res?.message ?? '');
    return false;
  }

}
