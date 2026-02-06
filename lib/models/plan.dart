import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../services/api.dart';
import 'translation.dart';

class Plan{
  final int id;
  final int price;
  final Translation type;
  final bool isLimit;
  final bool isDefault;

  Plan({required this.id, required this.type, required this.price, required this.isLimit, required this.isDefault});

  static Future<List<Plan>> fetchActivePlan()async{
    final res = await Api().get(path: 'api/member/types');
    if(res?.success ?? false){
      GetIt.instance.get<Logger>().i(res!.data!['types']);
      return [for (var method in res!.data!['types']) fromJson(method)];
    }
    return [];
  }
  static Plan fromJson(Map<String, dynamic> json) {
    return Plan(
      id: json['id'],
      price: json['price'],
      type: Translation.fromFieldName('type', json),
      isLimit: json['limit'] == 1,
      isDefault: json['default'] == 1
    );
  }
}