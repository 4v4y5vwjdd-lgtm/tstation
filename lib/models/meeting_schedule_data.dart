import 'package:logger/logger.dart';
import 'package:path/path.dart';

import '../enums/meeting_status.dart';
import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';

const SCHEDULE_TYPE_DEAL = 'deal';
const SCHEDULE_TYPE_MYSTERY = 'mystery';
class MeetingScheduleData {
  final int id;
  final int modificationRemaining;
  final int modificationCount;
  final DateTime meetingTime;
  String verifyCode;
  final DateTime? viewedPartnerSelfie; // 是否已看过个人近照
  final DateTime? confirmAt;
  final MeetingStatus status;
  final bool isLocked;
  final int doerCancelRemaining;
  final int doerCancelCount;
  final int doerCancelMax;
  final int? cancelBy;
  final int userId;
  final int doerId;

  MeetingScheduleData({
    required this.id,
    required this.modificationRemaining,
    required this.modificationCount,
    required this.meetingTime,
    required this.verifyCode,
    required this.status,
    required this.isLocked,
    required this.doerCancelRemaining,
    required this.doerCancelCount,
    required this.doerCancelMax,
    required this.userId,
    required this.doerId,
    this.confirmAt,
    this.cancelBy,
    this.viewedPartnerSelfie,
  });

  factory MeetingScheduleData.fromJson(Map<String, dynamic> json) {
    return MeetingScheduleData(
      id: json['id'],
      modificationRemaining: json['modification_remaining'],
      modificationCount: json['modification_count'],
      meetingTime: toUtc(json['meeting_time']),
      verifyCode: json['verify_code'],
      confirmAt: json['confirmed_at'] != null ? toUtc(json['confirmed_at']) : null,
      status: MeetingStatusX.fromString(json['status']),
      isLocked: json['is_locked'] ?? false,
      doerCancelRemaining: json['doer_cancel_remaining'],
      doerCancelCount: json['doer_cancel_count'],
      doerCancelMax: json['doer_cancel_max'],
      cancelBy: json['cancel_by'],
      userId: json['user_id'],
      doerId: json['doer_id'],
      viewedPartnerSelfie: tryToUtc(json['viewed_partner_selfie'])
    );
  }

  static Future<MeetingScheduleData?> confirmed({required String scheduleType, required int scheduleId,required String input})async{
    final queries = {
      'schedule_type': scheduleType,
      'schedule_id': scheduleId.toString(),
      'input_code': input,
    };
    try{
      final res = await Api().get(path: 'api/meeting/confirmed', queries: queries);
      if(res?.success ?? false){
        if(res?.data == null || res!.data!.isEmpty) return null;
        return MeetingScheduleData.fromJson(res.data!);
      }
    }catch(e){
      rethrow;
    }
    return null;
  }

  static Future<bool> cancel({required String scheduleType, required int scheduleId}) async {
    final payload = {
      'schedule_type': scheduleType,
      'schedule_id': scheduleId,
    };
    final res = await Api().post(path: 'api/meeting/cancel', payload: payload);
    return res?.success ?? false;
  }
  static Future<MeetingScheduleData?> getMeetingSchedule({required String scheduleType, required int scheduleId}) async{
    final queries = {
      'schedule_type': scheduleType,
      'schedule_id': scheduleId.toString()
    };
    final res = await Api().get(path: 'api/meeting', queries: queries);
    if(res?.success ?? false){
      // getIt.get<Logger>().d((res!.data!));
      return MeetingScheduleData.fromJson(res!.data!);
    }
    return null;
  }
  static Future<MeetingScheduleData?> setMeetingSchedule(
      {required String scheduleType,
        required int scheduleId,
        required DateTime meetingTime}) async{
    final payload = {
      'schedule_type': scheduleType,
      'schedule_id': scheduleId,
      'meeting_time': meetingTime.toIso8601String(),
    };
    final res = await Api().post(path: 'api/meeting', payload: payload);
    if(res?.success ?? false){
      getIt.get<Logger>().d((res!.data!));
      return MeetingScheduleData.fromJson(res!.data!);
    }
    return null;
  }

  static Future<bool> markSelfieViewed({required String scheduleType, required int scheduleId})async{
    final payload = {
      'schedule_type': scheduleType,
      'schedule_id': scheduleId,
    };
    final res = await Api().post(path: 'api/meeting/mark', payload: payload);
    return res?.success ?? false;
  }
}