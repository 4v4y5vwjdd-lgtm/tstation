import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import 'deal_verification.dart';
import 'reason.dart';

class MysteryReport{
  final int id;
  final int mysteryId;
  final int ownerId;
  final int reporterId;
  final List<Reason> reasons;
  final String comment;
  final String status;
  final String dealVerify;
  final int? adminId;
  final DateTime createdAt;
  final DealVerification? verification;

  const MysteryReport(
      this.id,
      this.mysteryId,
      this.ownerId,
      this.reporterId,
      this.reasons,
      this.comment,
      this.status,
      this.dealVerify,
      this.adminId,
      this.createdAt,
      this.verification);

  factory MysteryReport.fromJson(Map<String, dynamic> json){
    List<Reason> reasonFull = [];
    if (json['reason_full'] != null) {
      reasonFull = (json['reason_full'] as List)
          .map((e) => Reason.fromJson(e))
          .toList();
    }
    return MysteryReport(json['id'], json['mystery_id'], json['owner_id'], json['reporter_id'], reasonFull, json['comment'], json['status'], json['deal_verify'], json['admin_id'], toUtc(json['created_at']),
        json['verify_id'] != null ? DealVerification.fromJson(json['verify']) : null);
  }

  static Future<MysteryReport?> getReport(int reportId)async{
    final res = await Api().get(path: 'api/report/mystery/$reportId');
    if(res?.success ?? false){
      getIt.get<Logger>().i(res!.data);
      return MysteryReport.fromJson(res!.data!['report']);
    }else{
      return null;
    }
  }

}