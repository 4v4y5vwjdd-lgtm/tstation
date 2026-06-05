import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import 'mystery_deal.dart';
import 'order.dart';
import 'paginated_data.dart';
final _logger = getIt.get<Logger>();
class ChatConversation{
  final int id;
  final String uuid;
  final String type;
  final int dealId;
  final int? orderId;
  final int applicantId;
  final int ownerId;
  final int status;
  final String last_message;
  final DateTime? last_time;
  final int applicant_unread;
  final int owner_unread;
  final DateTime createdAt;
  final dynamic deal;

  ChatConversation(
      this.type,
      this.dealId,
      this.orderId,
      this.applicantId,
      this.ownerId,
      this.status,
      this.last_message,
      this.last_time,
      this.applicant_unread,
      this.owner_unread,
      this.createdAt,
      this.id,
      this.uuid,
      this.deal);


  static ChatConversation? fromJson(Map<String, dynamic>? json) {
    if(json==null) return null;
    final dealJson = json['deal'];
    final deal = (json['type'] == 'deal')
        ? (dealJson != null ? Order.fromJson(dealJson) : null)
        : (dealJson != null ? MysteryDeal.fromJson(dealJson) : null);
    return ChatConversation(
        json['type'],
        json['deal_id'],
        json['order_id'],
        json['applicant_id'],
        json['owner_id'],
        json['status'],
        json['last_message'],
        json['last_time'] == null ? null : toUtc(json['last_time']),
        json['applicant_unread'],
        json['owner_unread'],
        toUtc(json['created_at']),
        json['id'],
        json['uuid'],
        deal
    );
  }

  static Future<ChatConversation?> fetchChatByUuid(String conversationUuid)async{
    final res = await Api().get(path: 'api/chat/conversation', queries: {'conversation_uuid': conversationUuid});
    if(res?.success ?? false){
      return ChatConversation.fromJson(res!.data!['conversation']);
    }else{
      _logger.e(res?.message);
      return null;
    }
  }

  static Future<ChatConversation?> getChatConversation(
      {required int ownerId,
      required int applicantId,
      required int dealId,
      required String type}) async {
    final res = await Api().post(path: 'api/chat/conversation', payload: {
      'owner_id': ownerId,
      'applicant_id': applicantId,
      'deal_id': dealId,
      'type': type
    });
    if (res?.success ?? false) {

      return ChatConversation.fromJson(res!.data!['conversation']);
    } else {
      _logger.e(res?.message);
      return null;
    }
  }
  static Future<ChatConversation?> getFinishedChatConversation(
      {required int ownerId,
        required int applicantId,
        required int dealId,
        required int orderId,
        required String type}) async {
    final res = await Api().post(path: 'api/chat/finished/conversation', payload: {
      'owner_id': ownerId,
      'applicant_id': applicantId,
      'deal_id': dealId,
      'type': type,
      'order_id':orderId
    });
    if (res?.success ?? false) {
      return ChatConversation.fromJson(res!.data!['conversation']);
    } else {
      _logger.e(res?.message);
      return null;
    }
  }

  static Future<PaginatedData<List<ChatConversation>>?> fetchChats({required int page})async{
    final request = {
      'page':page.toString(),
    };
    var res = await Api().get(
      path:'api/chat/chats',
      queries:request,
    );
    if (res?.success ?? false) {
      // _logger.d(res!.data!['conversations']);
      return PaginatedData.fromDealResponse(res!.data!['conversations'], [
        for (var conversation in res.data!['conversations']['data'])
          ChatConversation.fromJson(conversation)!
      ]);
    } else {
      return null;
    }
  }

  ChatConversation copyWith({
    int? id,
    String? uuid,
    String? type,
    int? dealId,
    int? orderId,
    int? applicantId,
    int? ownerId,
    int? status,
    String? last_message,
    DateTime? last_time,
    int? applicant_unread,
    int? owner_unread,
    DateTime? createdAt,
    dynamic deal,
  }) {
    return ChatConversation(
      type ?? this.type,
      dealId ?? this.dealId,
      orderId ?? this.orderId,
      applicantId ?? this.applicantId,
      ownerId ?? this.ownerId,
      status ?? this.status,
      last_message ?? this.last_message,
      last_time ?? this.last_time,
      applicant_unread ?? this.applicant_unread,
      owner_unread ?? this.owner_unread,
      createdAt ?? this.createdAt,
      id ?? this.id,
      uuid ?? this.uuid,
      deal ?? this.deal,
    );
  }
}