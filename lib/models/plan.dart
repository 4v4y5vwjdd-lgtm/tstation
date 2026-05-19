import 'dart:convert';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../services/api.dart';
import '../utils/misc.dart';
import 'translation.dart';

class Plan{
  final int id;
  final int price;
  final Translation type;
  final bool isLimit;
  final bool isDefault;
  final DateTime serviceTime;
  final int? futurePrice;
  final DateTime? startTime;
  Plan({required this.id, required this.type, required this.price, required this.isLimit, required this.isDefault, required this.serviceTime, this.futurePrice,  this.startTime});

  static Future<List<Plan>> fetchActivePlan()async{
    final res = await Api().get(path: 'api/member/types');
    if(res?.success ?? false){
      GetIt.instance.get<Logger>().i(res!.data!);
      List<Plan> plans = [];
      for (var json in res!.data!['types']){
        json['now'] = res.data!['now'];
        plans.add(fromJson(json));
      }
      return plans;
    }
    return [];
  }

  static Future<Plan> fetchMyPlan()async{
    final res = await Api().get(path: 'api/member/type');
    if(res?.success ?? false){
      GetIt.instance.get<Logger>().i(res!.data!);
      final json = res!.data!['type'];
      json['now'] = res.data!['now'];
      return Plan.fromJson(json);
    }
    throw Exception(res?.message ?? '');
  }
  static Plan fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'],
      price: json['price'],
      type: Translation.fromFieldName('type', json),
      isLimit: json['limit'] == 1,
      isDefault: json['default'] == 1,
      serviceTime: toUtc(json['now']),
      futurePrice: json['new_price'],
      startTime: json['start_new_price'] != null ? toUtc(json['start_new_price']): null,
    );
  }

  Plan copyWith({
    int? id,
    int? price,
    Translation? type,
    bool? isLimit,
    bool? isDefault,
    DateTime? serviceTime,
    int? futurePrice,
    DateTime? startTime,
  }) {
    return Plan(
      id: id ?? this.id,
      price: price ?? this.price,
      type: type ?? this.type,
      isLimit: isLimit ?? this.isLimit,
      isDefault: isDefault ?? this.isDefault,
      serviceTime: serviceTime ?? this.serviceTime,
      futurePrice: futurePrice ?? this.futurePrice,
      startTime: startTime ?? this.startTime,
    );
  }
}