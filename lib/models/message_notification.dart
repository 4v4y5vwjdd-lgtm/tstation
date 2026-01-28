import '../services/api.dart';
import 'mystery_order.dart';
import 'paginated_data.dart';

class MessageNotification {
  final int id;
  final String title;
  final int doerId;
  final int userId;
  final String type;

  const MessageNotification({required this.id,
    required this.title,
    required this.doerId,
    required this.userId,
    required this.type});

  static MessageNotification fromJson(Map<String, dynamic> json) {
    return MessageNotification(id: json['id'],
        title: json['title'],
        doerId: json['doer_id'],
        userId: json['user_id'],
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
      return PaginatedData.fromDealResponse(res!.data!['message'], [
        for (var messageNotification in res.data!['message']['data'])
          MessageNotification.fromJson(messageNotification)
      ]);
    } else {
      return null;
    }
  }
}
