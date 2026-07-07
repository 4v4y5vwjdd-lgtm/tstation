class ProductImageModel {
  final String url;
  final String path;
  final String thumbnailUrl;
  final String thumbnailPath;
  final int sort;

  const ProductImageModel({
    required this.url,
    required this.path,
    required this.thumbnailUrl,
    required this.thumbnailPath,
    required this.sort,
  });

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    final url =  json['url'] ?? '';
    final path=json['path'] ?? '';
    return ProductImageModel(
        url: url,
        path: path,
        thumbnailUrl: (json['thumbnail_url'] != null && json['thumbnail_url'].toString().isNotEmpty)
            ? json['thumbnail_url']
            : url,
        thumbnailPath: (json['thumbnail_path'] != null && json['thumbnail_path'].toString().isNotEmpty)
            ? json['thumbnail_path']
            : path,

        sort: json['sort']
    );
  }

  /// 列表/预览等非放大场景使用的图片地址。
  String get displayUrl =>
      thumbnailUrl.isNotEmpty ? thumbnailUrl : url;

  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'path': path,
      'thumbnail_url': thumbnailUrl,
      'thumbnail_path': thumbnailPath,
    };
  }
}