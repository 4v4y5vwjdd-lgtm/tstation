
import 'package:flutter/cupertino.dart';

import '../../../enums/salary_type.dart';


///   发送请求盲盒任务数据
@immutable
class MysteryOrderRequest{
  const MysteryOrderRequest({
    required this.title,
    required this.price,
    required this.salaryType,
    required this.maxParticipants,
    required this.minServiceDuration,
    required this.images,
  });
  final String title;
  final double? price;
  final SalaryType salaryType;
  final int? maxParticipants;
  final int minServiceDuration;
  final List<String>? images; // 存储Base64的字符串列表

  /// 转换为api发送时的json格式
  Map<String, dynamic> toJson(){
    return {
      'title': title,
      'price': price,
      'salary_type_id': salaryType.id,
      'max_participants': maxParticipants,
      'min_service_duration': minServiceDuration,
      'images': images
    };
  }
  @override
  String toString() {
    return '$runtimeType '
        '(title: "$title", price: $price), '
        'salary type is ${salaryType.name}, '
        'max_participants: $maxParticipants, '
        'min_service_duration: $minServiceDuration, ';
  }
}
