import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import 'paginated_data.dart';

class CVModel{
  int id;
  String transactionNo;
  int userId;
  int points;
  int? orderId;
  int finalPoints;
  int bizType;
  /// 該筆貢獻值使用的會員倍率（與後端 member_types.rate 一致，如 1、10）。
  int booter;
  /// 後端依 biz_types 與 Accept-Language 解析的展示標題（有則優先於本地 L10n）。
  String? bizTypeLabel;
  String? title; // bizType为 1 或 2 时为订单的title。
  String? orderTitle;
  String? remark;
  DateTime createdAt;
  String status;

  CVModel({
    required this.id,
    required this.transactionNo,
    required this.userId,
    required this.points,
    required this.finalPoints,
    required this.bizType,
    required this.booter,
    this.bizTypeLabel,
    this.title,
    this.orderTitle,
    this.remark,
    required this.createdAt,
    required this.status,
    this.orderId
  });

  static int _parseBooter(Map<String, dynamic> json) {
    final raw = json['booter'] ?? json['action_type'];
    if (raw is int) {
      return raw;
    }
    if (raw is num) {
      return raw.toInt();
    }
    return int.tryParse('$raw') ?? 1;
  }

  factory CVModel.fromJson(Map<String, dynamic> json) {
    return CVModel(
        id: json['id'],
        transactionNo: json['transaction_no'],
        userId: json['user_id'] ,
        points: json['points'] ,
        finalPoints: json['final_points'],
        bizType: json['biz_type'],
        booter: _parseBooter(json),
        bizTypeLabel: () {
          final raw = json['biz_type_label'];
          if (raw == null) {
            return null;
          }
          final s = raw.toString().trim();
          return s.isEmpty ? null : s;
        }(),
        title: json['title'],
        orderTitle: () {
          final raw = json['order_title'];
          if (raw == null) return null;
          final s = raw.toString().trim();
          return s.isEmpty ? null : s;
        }(),
        remark: json['remark'],
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
        status: json['status'],
        orderId: json['order_id']
    );
  }


  static  Future<PaginatedData<List<List<CVModel>>>?> fetchList({
    int page = 1,
    DateTime? dateFilter,
    dynamic bizType,
    bool juryRewardOnly = false,
  }) async{
    var queries =  {
      'page': page.toString(),
    };
    if(dateFilter != null){
      queries['date_filter']=dateFilter.toString();
    }
    if (juryRewardOnly) {
      queries['jury_reward_only'] = '1';
    } else if (bizType != null) {
      if (bizType is List) {
        for (var i = 0; i < bizType.length; i++) {
          queries['biz_type[$i]'] = bizType[i].toString();
        }
      } else {
        queries['biz_type'] = bizType.toString();
      }
    }
    final res = await Api().get(path: 'api/cv', queries: queries);

    if(res?.success ?? false){
      // getIt.get<Logger>().d(res!.data!['cvs']);
      return PaginatedData.fromDealResponse(
        res!.data!['cvs'],
        [
          for (var cvs in res.data!['cvs']['data']) [for (var cv in cvs) CVModel.fromJson(cv)]
        ],
      );
    }
    getIt.get<Logger>().e(res?.message);
    return null;
  }


}