import '../../../models/paginated_data.dart';
import '../../../services/api.dart';
import '../../../utils/toast.dart';

/// 闲置物品列表行（首页 / 搜索列表共用）。
typedef IdleMarketItem = ({
int id,
String title,
num price,
List<String> imageUrls,
DateTime publishedAt,
});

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

IdleMarketProductDetail idleMarketDetailFromJson(Map<String, dynamic> json) {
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

/// 闲置物品 API（`/api/idle/product`）。
class IdleProductApi {
  static const _feedPath = '/api/idle/product';
  static const _searchPath = '/api/idle/product/search';

  /// 首页信息流。
  static Future<PaginatedData<List<IdleMarketItem>>?> listFeed({
    required int page,
    int? limit,
  }) {
    return _fetchProducts(
      path: _feedPath,
      page: page,
      limit: limit,
    );
  }

  /// 物品详情。
  static Future<IdleMarketProductDetail?> fetchDetail(int id) async {
    final res = await Api().get(path: '$_feedPath/$id');
    if (res?.success ?? false) {
      final product = res!.data!['product'];
      if (product is Map) {
        return idleMarketDetailFromJson(Map<String, dynamic>.from(product));
      }
      return null;
    }
    AppToast.alert(res?.message ?? '');
    return null;
  }

  /// 关键词搜索。
  static Future<PaginatedData<List<IdleMarketItem>>?> search({
    required int page,
    required String keywords,
    int? limit,
  }) {
    return _fetchProducts(
      path: _searchPath,
      page: page,
      limit: limit,
      keywords: keywords.trim(),
    );
  }

  static Future<PaginatedData<List<IdleMarketItem>>?> _fetchProducts({
    required String path,
    required int page,
    int? limit,
    String? keywords,
  }) async {
    final queries = <String, String?>{
      'page': page.toString(),
      if (limit != null) 'limit': limit.toString(),
      if (keywords != null && keywords.isNotEmpty) 'keywords': keywords,
    };

    final res = await Api().get(path: path, queries: queries);
    if (res?.success ?? false) {
      final products = res!.data!['products'];
      if (products is! Map<String, dynamic>) {
        return null;
      }
      final pagination = Map<String, dynamic>.from(products);
      final data = pagination['data'];
      final rows = <IdleMarketItem>[];
      if (data is List) {
        for (final item in data) {
          if (item is Map) {
            rows.add(idleMarketItemFromJson(Map<String, dynamic>.from(item)));
          }
        }
      }
      return PaginatedData.fromDealResponse(pagination, rows);
    }

    AppToast.alert(res?.message ?? '');
    return null;
  }
}
