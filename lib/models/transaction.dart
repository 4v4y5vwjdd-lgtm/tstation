import '../enums/transaction_type.dart';
import '../services/api.dart';
import '../utils/misc.dart';

import 'order.dart';
import 'paginated_data.dart';

/// Table `user_trans`
class Transaction {
  final double? flowIn;
  final double? flowOut;
  final Order order;
  final TransactionType type;
  final DateTime createTime;

  Transaction({
    this.flowIn, // `in` column
    this.flowOut, // `out` column
    required this.order,
    required this.type,
    required this.createTime,
  });

  static Transaction fromJson(Map<String, dynamic> json) {
    return Transaction(
      flowIn: double.tryParse(json['in'].toString()),
      flowOut: double.tryParse(json['out'].toString()),
      type: TransactionType.fromFieldName(json['type']),
      order: Order.fromJson(json['deal']),
      createTime: toUtc(json['created_at']),
    );
  }

  static Future<PaginatedData<List<List<Transaction>>>?> fetchUserTransactions({
    required int page,
    DateTime? filter,
    TransactionType? type,
  }) async {
    Map<String, String> query = {
      'page': page.toString(),
    };
    if (filter != null) {
      query['year'] = filter.year.toString();
      query['month'] = filter.month.toString();
    }
    if (type != null) {
      query['type'] = type.name;
    }
    var res = await Api().get(
      path: '/api/payment/transactions',
      queries: query,
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(
        res!.data!['transactions'],
        [
          for (var tran in res.data!['transactions']['data']) [for (var t in tran) Transaction.fromJson(t)]
        ],
      );
    }
    return null;
  }
}
