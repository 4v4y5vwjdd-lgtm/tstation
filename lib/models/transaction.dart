import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../enums/transaction_type.dart';
import '../services/api.dart';
import '../utils/misc.dart';

import 'order.dart';
import 'paginated_data.dart';
import 'translation.dart';

/// Table `user_trans`
/*class Transaction {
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
}*/
class Transaction{
  final int id;
  final num amount;
  final TransactionType type;
  final int category;
  final int? dealId;
  final DateTime createTime;
  final String? orderId;
  final Translation typeName;
  final String status;
  final String? targetName;
  final String? listingTitle;

  Transaction( {
    required this.id,
    required this.amount,
    required this.category,
    required this.type,
    required this.createTime,
    required this.orderId,
    required this.dealId,
    required this.typeName,
    required this.status,
    this.targetName,
    this.listingTitle,
  });

  static Transaction fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] is String ? int.parse(json['id']) : json['id'],
      amount: json['amount'],
      category: json['biz_type'],
      type: TransactionType.fromFieldName(json['type']),
      createTime: json['createTime'] != null ? toLocale(json['createTime']): DateTime.now().subtract(Duration(days: 1)),
      orderId: json['order_id'],
      dealId: json['deal_id'],
      typeName: Translation.fromFieldName('type_name', json),
      status: json['status'],
      targetName: json['target_user_name'],
      listingTitle: json['listing_title']?.toString(),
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
      query['filter'] = '${filter.year}-${filter.month}';
    }
    if (type != null) {
      query['type'] = type.name;
      GetIt.instance.get<Logger>().i(type.name);
    }
    try{
      var res = await Api().get(
        path: '/api/payment/transactions',
        queries: query,
      );
      if (res?.success ?? false) {
        GetIt.instance.get<Logger>().i(res!.data!['transactions']);
        return PaginatedData.fromDealResponse(
          res!.data!['transactions'],
          [
            for (var tran in res.data!['transactions']['data']) [for (var t in tran) Transaction.fromJson(t)]
          ],
        );
      }
    }catch(e){
      GetIt.instance.get<Logger>().i(e);
    }
    return null;
  }
}