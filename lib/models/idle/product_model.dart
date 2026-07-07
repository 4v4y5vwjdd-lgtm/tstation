import '../../enums/verify_status.dart';
import 'product_image_model.dart';

enum ProductStatus {
  selling,
  sold,
  off,
}

class ProductModel {

  final int id;
  final int userId;
  final String title;
  final String productId;

  final double price;

  final String description;

  final String contact;

  final ProductStatus status;
  final VerifyStatus verify;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ProductImageModel> images;
  final DateTime? publishedAt;
  final String? rejectionReason;

  final int condition;           // 物品状况索引 (0-4)
  final String conditionTitle;   // 后端翻译好的状况标题
  final String conditionDesc;    // 后端翻译好的状况描述
  final String deliveryMethod;   // 交收方式
  final int? categoryId;
  final bool sellerKycVerified;
  const ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.contact,
    required this.status,
    required this.images,
    required this.verify,
    required this.createdAt,
    required this.updatedAt,
    required this.userId,
    required this.productId,
    this.publishedAt,
    required this.condition,
    required this.conditionTitle,
    required this.conditionDesc,
    required this.deliveryMethod,
    this.categoryId,
    this.rejectionReason,
    this.sellerKycVerified = false,
  });
  bool get isFree => price == 0;
  factory ProductModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ProductModel(
      id: json['id'],
      title: json['title'],
      price: double.parse(
        json['price'].toString(),
      ),
      description:
      json['description'] ?? '',
      contact: json['contact'] ?? '',
      status: ProductStatus.values[
      json['status']],
      createdAt: DateTime.parse(
        json['created_at'],
      ),
      updatedAt: DateTime.parse(
        json['updated_at'],
      ),
      images:(json['images'] as List<dynamic>)
          .map((e) => ProductImageModel.fromJson(e))
          .toList()
        ..sort((a, b) => a.sort.compareTo(b.sort)),
      verify: VerifyStatus.fromFieldName(parseVerifyStatus(json['verify'])),
      userId: json['user_id'],
      publishedAt: json['published_at'] != null ? DateTime.parse(json['published_at']) : null,
      productId: json['product_id'],
      condition: json['condition'] ?? 1,
      conditionTitle: json['condition_detail']?['title'] ?? '',
      conditionDesc: json['condition_detail']?['description'] ?? '',
      deliveryMethod: json['delivery_method'] ?? '',
      categoryId: json['category_id'] == null
          ? null
          : (json['category_id'] as num).toInt(),
      rejectionReason: json['reject_reason'],
      sellerKycVerified: json['seller_kyc_verified'] == true,
    );
  }
  static String parseVerifyStatus(dynamic verify) {
    final v = verify?.toString() ?? 'pending';
    if (v == 'decline') {
      return 'declined';
    }
    if (v == 'verify') {
      return 'verified';
    }
    return v;
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'price': price,
      'description': description,
      'contact': contact,
      'status': status.index,
    };
  }

  ProductModel copyWith({
    int? id,
    String? title,
    double? price,
    String? description,
    String? contact,
    ProductStatus? status,
    DateTime? createdAt,
    List<ProductImageModel>? images,
    VerifyStatus? verify,
    int? userId,
    DateTime? publishedAt,
    String? productId,
    DateTime? updatedAt,
    int? condition,
    String? conditionTitle,
    String? conditionDesc,
    String? deliveryMethod,
    String? rejectionReason,
    int? categoryId,
    bool? sellerKycVerified,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      price: price ?? this.price,
      description:
      description ?? this.description,
      contact: contact ?? this.contact,
      status: status ?? this.status,
      createdAt:
      createdAt ?? this.createdAt,
      images: images ?? this.images,
      verify: verify ?? this.verify,
      userId: userId ?? this.userId,
      publishedAt: publishedAt ?? this.publishedAt,
      productId: productId ?? this.productId,
      updatedAt: updatedAt ?? this.updatedAt,
      condition: condition ?? this.condition,
      conditionTitle: conditionTitle ?? this.conditionTitle,
      conditionDesc: conditionDesc ?? this.conditionDesc,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      categoryId: categoryId ?? this.categoryId,
      sellerKycVerified: sellerKycVerified ?? this.sellerKycVerified,
    );
  }
}