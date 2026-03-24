import 'reason.dart';

class DealVerification{
  final List<Reason> reason;
  final String comment;

  const DealVerification(this.reason, this.comment);



  factory DealVerification.fromJson(Map<String, dynamic> json){
    List<Reason> reasonFull = [];
    if (json['reason_full'] != null) {
      reasonFull = (json['reason_full'] as List)
          .map((e) => Reason.fromJson(e))
          .toList();
    }
    return DealVerification(reasonFull, json['comment']);
  }
}