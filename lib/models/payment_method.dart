import '../services/api.dart';
import 'translation.dart';

class PaymentMethod {
  final int id;
  final Translation name;
  final String? photoUrl;
  final String? path;

  PaymentMethod({
    required this.id,
    required this.name,
    this.photoUrl,
    required this.path
  });

  static PaymentMethod fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'],
      name: Translation.fromFieldName('name', json),
      photoUrl: json['photo_url'],
      path: json['path'],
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
