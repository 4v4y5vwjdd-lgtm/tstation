import '../services/api.dart';
import 'translation.dart';

class PaymentMethod {
  final int id;
  final Translation name;
  final String? photoUrl;
  final String? path;
  final String? missionPath;
  final String? mysteryPath;
  PaymentMethod({
    required this.id,
    required this.name,
    this.photoUrl,
    required this.path,
    required this.missionPath,
    required this.mysteryPath,
  });

  static PaymentMethod fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      name: Translation.fromFieldName('name', json),
      photoUrl: json['photo_url'],
      path: json['path'],
      missionPath: json['mission_path'],
      mysteryPath: json['mystery_path']
    );
  }

  static Future<List<PaymentMethod>> fetch() async {
    var res = await Api().get(path: '/api/payment');
    if (res?.success ?? false) {
      return [for (var method in res!.data!['payment_methods']) fromJson(method)];
    }
    return [];
  }
}
