import '../models/idle/product_image_model.dart';
import '../models/order.dart';

/// 列表/预览用缩略图；放大用原图。兼容 thumb_url / thumbnail_url。
String remoteImagePreviewFromMap(Map<dynamic, dynamic> map) {
  final full = map['url']?.toString() ?? '';
  final thumb = map['thumb_url']?.toString().trim() ??
      map['thumbnail_url']?.toString().trim() ??
      '';
  return thumb.isNotEmpty ? thumb : full;
}

String remoteImageFullFromMap(Map<dynamic, dynamic> map) {
  return map['url']?.toString() ?? '';
}

String remoteImagePreviewFromUrl(String? url) {
  final u = url?.trim() ?? '';
  return u;
}

String remoteImageFullFromUrl(String? url) => remoteImagePreviewFromUrl(url);

String remoteImagePreviewFromOrder(Order order, int index) {
  final thumbs = order.thumbUrls;
  if (index < thumbs.length && thumbs[index] != null) {
    return thumbs[index].toString();
  }
  return order.imageUrls[index].toString();
}

String remoteImageFullFromOrder(Order order, int index) {
  return order.imageUrls[index].toString();
}

String remoteImagePreviewFromProduct(ProductImageModel image) {
  return image.displayUrl;
}

String remoteImageFullFromProduct(ProductImageModel image) {
  return image.url;
}

bool remoteImageMapHasUrl(dynamic raw) {
  if (raw is! Map) return false;
  return raw['url']?.toString().trim().isNotEmpty ?? false;
}

List<Map<dynamic, dynamic>> remoteImageMapsFromList(List<dynamic>? raw) {
  if (raw == null || raw.isEmpty) return const [];
  return [
    for (final item in raw)
      if (item is Map && remoteImageMapHasUrl(item))
        Map<dynamic, dynamic>.from(item),
  ];
}

bool remoteImageListHasAny(List<dynamic>? raw) {
  return remoteImageMapsFromList(raw).isNotEmpty;
}
