import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import 'deal_verification.dart';
import 'reason.dart';

class DealReport{
  final int id;
  final int dealId;
  final int dealerId;
  final int reporterId;
  final List<Reason> reasons;
  final String comment;
  final String status;
  final String dealVerify;
  final int? adminId;
  final DateTime createdAt;
  final DealVerification? verification;

  const DealReport(
      this.id,
      this.dealId,
      this.dealerId,
      this.reporterId,
      this.reasons,
      this.comment,
      this.status,
      this.dealVerify,
      this.adminId,
      this.createdAt,
      this.verification);

  factory DealReport.fromJson(Map<String, dynamic> json){
    List<Reason> reasonFull = [];
    if (json['reason_full'] != null) {
      reasonFull = (json['reason_full'] as List)
          .map((e) => Reason.fromJson(e))
          .toList();
    }
    return DealReport(json['id'], json['deal_id'], json['dealer_id'], json['reporter_id'], reasonFull, json['comment'], json['status'], json['deal_verify'], json['admin_id'], toUtc(json['created_at']),
    json['verify_id'] != null ? DealVerification.fromJson(json['verify']) : null);
  }
  
  static Future<DealReport?> getReport(int reportId)async{
    final res = await Api().get(path: 'api/report/order/$reportId');
    if(res?.success ?? false){
      getIt.get<Logger>().i(res!.data);
      return DealReport.fromJson(res!.data!['report']);
    }else{
      return null;
    }
  }

}