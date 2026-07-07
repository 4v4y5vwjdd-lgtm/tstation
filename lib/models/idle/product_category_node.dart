import '../translation.dart';
import '../../config/definition.dart';
import '../../enums/supported_locale.dart';

class ProductCategoryNode {
  const ProductCategoryNode({
    required this.id,
    required this.name,
    this.children = const [],
  });

  final int id;
  final Translation name;
  final List<ProductCategoryNode> children;

  bool get isLeaf => children.isEmpty;

  String get localizedName =>
      name.get(AppLocalization.currentLocale ?? SupportedLocale.en);

  String localizedPath(List<ProductCategoryNode> roots) {
    final path = pathTo(roots, id);
    if (path == null || path.isEmpty) {
      return localizedName;
    }
    return path.map((node) => node.localizedName).join(' > ');
  }

  static ProductCategoryNode? findById(
      List<ProductCategoryNode> roots,
      int id,
      ) {
    for (final root in roots) {
      final found = root._findById(id);
      if (found != null) {
        return found;
      }
    }
    return null;
  }

  static List<ProductCategoryNode>? pathTo(
      List<ProductCategoryNode> roots,
      int id,
      ) {
    for (final root in roots) {
      final path = root._pathTo(const [], id);
      if (path != null) {
        return path;
      }
    }
    return null;
  }

  ProductCategoryNode? _findById(int id) {
    if (this.id == id) {
      return this;
    }
    for (final child in children) {
      final found = child._findById(id);
      if (found != null) {
        return found;
      }
    }
    return null;
  }

  List<ProductCategoryNode>? _pathTo(
      List<ProductCategoryNode> ancestors,
      int id,
      ) {
    final path = [...ancestors, this];
    if (this.id == id) {
      return path;
    }
    for (final child in children) {
      final found = child._pathTo(path, id);
      if (found != null) {
        return found;
      }
    }
    return null;
  }

  factory ProductCategoryNode.fromJson(Map<String, dynamic> json) {
    final childrenJson = json['children'] as List<dynamic>? ?? [];
    return ProductCategoryNode(
      id: (json['id'] as num).toInt(),
      name: Translation.fromFieldName('name', json),
      children: [
        for (final child in childrenJson)
          ProductCategoryNode.fromJson(child as Map<String, dynamic>),
      ],
    );
  }
}
