import '../services/api.dart';
import 'translation.dart';

class WithdrawBank {
  final int id;
  final Translation name;
  final bool isOther;
  final int sortOrder;
  final bool isActive;

  WithdrawBank({
    required this.id,
    required this.name,
    required this.isOther,
    required this.sortOrder,
    required this.isActive,
  });

  /// 解析 JSON
  factory WithdrawBank.fromJson(Map<String, dynamic> json) {
    return WithdrawBank(
      id: json['id'],
     name: Translation.fromFieldName('name', json),
      isOther: (json['is_other'] ?? 0) == 1,
      sortOrder: json['sort_order'] ?? 0,
      isActive: (json['is_active'] ?? 1) == 1,
    );
  }

  static Future<List<WithdrawBank>> fetchBanks()async{
    final res = await Api().get(path: 'api/banks');
    if(res?.success ?? false){
      return [for (var bank in res!.data!['banks']) WithdrawBank.fromJson(bank)];
    }
    return [];
  }
}
