import '../services/api.dart';
import 'mystery_order.dart';
import 'order.dart';
import 'paginated_data.dart';

class MessageNotification {
  final int id;
  final dynamic order;
  final int doerId;
  final int userId;
  final String type;
  final String orderId;
  final bool userRead;
  final bool doerRead;

  const MessageNotification({required this.id,
    required this.userRead,
    required this.doerRead,
    required this.order,
    required this.doerId,
    required this.userId,
    required this.type,
  required this.orderId});

  static MessageNotification fromJson(Map<String, dynamic> json) {
    return MessageNotification(id:
        json['id'],
        order: json['type'] == 'deal' ? Order.fromJson(json['order']) : MysteryOrder.fromJson(json['order']),
        doerId: json['doer_id'],
        userId: json['user_id'],
        orderId: json['order_id'],
        userRead: json['user_read'] == 1,
        doerRead: json['doer_read'] == 1,
        type: json['type']);
  }

  static Future<PaginatedData<List<MessageNotification>>?> fetchOrders({required int page})async{
    final request = {
      'page':page.toString(),
    };
    var res = await Api().get(
      path:'api/notification/orders',
      queries:request,
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(res!.data!['messages'], [
        for (var messageNotification in res.data!['messages']['data'])
          MessageNotification.fromJson(messageNotification)
      ]);
    } else {
      return null;
    }
  }

  MessageNotification copyWith({
    bool? userRead,
    bool? doerRead,
  }) {
    return MessageNotification(
      orderId: orderId ,
      order: order,
      userRead: userRead ?? this.userRead,
      doerRead: doerRead ?? this.doerRead,
      id: id, doerId: doerId, userId: userId, type:type,
    );
  }
}
