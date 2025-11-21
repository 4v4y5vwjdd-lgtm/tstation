
import 'package:flutter/cupertino.dart';

import '../../../enums/salary_type.dart';


///   发送请求盲盒任务数据
@immutable
class MysteryOrderRequest{
  const MysteryOrderRequest({
    required this.title,
    required this.price,
    required this.salaryType
  });
  final String title;
  final double? price;
  final SalaryType salaryType;

  /// 转换为api发送时的json格式
  Map<String, dynamic> toJson(){
    return {
      'title': title,
      'price': price,
      'salary_type_id': salaryType.id
    };
  }
  @override
  String toString() {
    return '$runtimeType '
        '(title: "$title", price: $price), '
        'salary type is ${salaryType.name}';
  }
}
