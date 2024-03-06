import '../services/api.dart';
import 'translation.dart';

class PaymentMethod {
  final int id;
  final Translation name;

  PaymentMethod({
    required this.id,
    required this.name,
  });

  static PaymentMethod fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      name: Translation.fromFieldName('name', json),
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
