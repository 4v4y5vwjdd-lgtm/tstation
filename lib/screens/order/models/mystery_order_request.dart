
import 'package:flutter/cupertino.dart';

import '../../../models/tag.dart';

///   发送请求盲盒任务数据
@immutable
class MysteryOrderRequest{
  const MysteryOrderRequest( {
    required this.title,
    required this.price,
    required this.maxParticipants,
    required this.minServiceDuration,
    required this.images,
    this.isMystery = false,
    this.tags,
    this.details,
    this.categoryId,
  });
  final String title;
  final double? price;
  final int? maxParticipants;
  final int minServiceDuration;
  final List<String>? images; // 存储Base64的字符串列表
  final bool isMystery;
  final List<Tag>? tags;
  final String? details;
  final int? categoryId;

  /// 转换为api发送时的json格式
  Map<String, dynamic> toJson(){
    final m = <String, dynamic>{
      'title': title,
      'price': price,
      'max_participants': maxParticipants,
      'min_service_duration': minServiceDuration,
      'images': images,
      'mystery': isMystery,
      'tags': tags?.map((e) => e.text).toList(),
      'details': details,
    };
    if (!isMystery) {
      m['category_id'] = categoryId;
    }
    return m;
  }
  @override
  String toString() {
    return '$runtimeType '
        '(title: "$title", price: $price), '
        'max_participants: $maxParticipants, '
        'min_service_duration: $minServiceDuration, ';
  }
}
