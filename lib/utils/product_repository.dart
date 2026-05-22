import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:requests/requests.dart';

import '../config/definition.dart';
import '../models/idle/product_image_model.dart';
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

/// 我的物品列表行
typedef IdleMineItem = ({
int id,
String title,
num price,
int status,
String verify,
String contact,
List<String> imageUrls,
DateTime publishedAt,
DateTime updatedAt,
});

///  0 发布中，1 已售出，2 已下架。
abstract final class IdleProductMineStatus {
  static const int selling = 0;
  static const int sold = 1;
  static const int off = 2;
}

/// 闲置物品详情。
typedef IdleMarketProductDetail = ({
int id,
String title,
num price,
String description,
String contact,
List<String> imageUrls,
DateTime publishedAt,
});

List<String> _parseIdleMarketImageUrls(dynamic raw) {
  if (raw is! List) return [];
  final urls = <String>[];
  for (final entry in raw) {
    if (entry is String && entry.isNotEmpty) {
      urls.add(entry);
    } else if (entry is Map) {
      final url = entry['url']?.toString();
      if (url != null && url.isNotEmpty) urls.add(url);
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
  static Future<IdleMarketProductDetail?> fetchDetail(int id) async {
    final res = await Api().get(path: '$_feedPath/$id');
    if (res?.success ?? false) {
      final product = res!.data!['product'];
      if (product is Map) {
        final json = Map<String, dynamic>.from(product);
        final item = idleMarketItemFromJson(json);
        return (
        id: item.id,
        title: item.title,
        price: item.price,
        description: json['description']?.toString() ?? '',
        contact: json['contact']?.toString() ?? '',
        imageUrls: item.imageUrls,
        publishedAt: item.publishedAt,
        );
      }
      return null;
    }
    AppToast.alert(res?.message ?? '');
    return null;
  }

  /// 我的物品各状态数量
  static Future<IdleMineStatusCounts?> fetchMineCounts() async {
    final res = await Api().get(path: _mineCountsPath);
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

  /// 我的物品列表；[status] 为 [IdleProductMineStatus] 常量。
  static Future<PaginatedData<List<IdleMineItem>>?> fetchMine({
    required int status,
    required int page,
    int? limit,
  }) {
    return _fetchProductPages(
      path: _minePath,
      page: page,
      limit: limit,
      status: status,
      parseRow: (json) {
        final item = idleMarketItemFromJson(json);
        final statusRaw = json['status'];
        final rowStatus = statusRaw is int
            ? statusRaw
            : (statusRaw is num
            ? statusRaw.toInt()
            : IdleProductMineStatus.selling);
        final updatedRaw = json['updated_at'];
        DateTime updatedAt = item.publishedAt;
        if (updatedRaw is String) {
          updatedAt = DateTime.tryParse(updatedRaw) ?? updatedAt;
        }

        return (
        id: item.id,
        title: item.title,
        price: item.price,
        status: rowStatus,
        verify: json['verify']?.toString() ?? 'pending',
        contact: json['contact']?.toString() ?? '',
        imageUrls: item.imageUrls,
        publishedAt: item.publishedAt,
        updatedAt: updatedAt,
        );
      },
    );
  }

  /// 关键词搜索。
  static Future<PaginatedData<List<IdleMarketItem>>?> search({
    required int page,
    required String keywords,
    int? limit,
  }) {
    return _fetchProductPages(
      path: _searchPath,
      page: page,
      limit: limit,
      keywords: keywords.trim(),
      parseRow: idleMarketItemFromJson,
    );
  }

  static Future<PaginatedData<List<T>>?> _fetchProductPages<T>({
    required String path,
    required int page,
    int? limit,
    String? keywords,
    int? status,
    required T Function(Map<String, dynamic> json) parseRow,
  }) async {
    final queries = <String, String?>{
      'page': page.toString(),
      if (limit != null) 'limit': limit.toString(),
      if (keywords != null && keywords.isNotEmpty) 'keywords': keywords,
      if (status != null) 'status': status.toString(),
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

  static Future<bool> store({
    required String title,
    required String price,
    required String description,
    required String contact,
    required List<File> newImages,
    required List<ProductImageModel> keepImages,
    int? id,
  }) async {
    try {
      final uri = Uri.https(
        AppConnectivity.appHost,
        '/api/idle/product/store',
      );

      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(Api().defaultHeaders);

      // ======================
      // 1. 基础字段
      // ======================
      request.fields['title'] = title.trim();
      request.fields['price'] = price.trim();
      request.fields['description'] = description.trim();
      request.fields['contact'] = contact.trim();

      if (id != null) {
        request.fields['id'] = id.toString();
      }

      // ======================
      // 2. 旧图片（保证顺序）
      // ======================


      request.fields['keep_images'] = jsonEncode(
        keepImages.map((e) => e.toJson()).toList(),
      );

      // ======================
      // 3. 新图片（保持顺序）
      // ======================
      for (final file in newImages) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'images', // ❗统一，不要 images[]
            file.path,
          ),
        );
      }

      // ======================
      // 4. 请求发送
      // ======================
      final response = await request.send();
      final res = await http.Response.fromStream(response);

      final dealResponse = DealResponse.fromJson(
        res.json(),
        ResponseInfo.fromResponse(res),
      );

      if (dealResponse.success) return true;

      print('Upload failed: $dealResponse');
      return false;
    } catch (e) {
      print('store error: $e');
      return false;
    }
  }
}
