import 'dart:async';

import '../enums/order_type.dart';

class ChatStatusService {
  OrderType? currentType;
  String? currentOrderId;
  final _messageStreamController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messageStream => _messageStreamController.stream;
  // 收到消息时，调用这个方法发往流
  void notifyNewMessage(Map<String, dynamic> data) {
    _messageStreamController.add(data);
  }
  String getChannelId(OrderType type, String orderId) {
    return '${type.name}_$orderId';
  }

  String getRef(String channelId){
    return 'chats/$channelId/messages';
  }

  void setActiveChat(OrderType type, String orderId) {
    currentType = type;
    currentOrderId = orderId;
  }

  bool isCurrentChat(String incomingChannelId) {
    if (currentType == null || currentOrderId == null) return false;
    return getChannelId(currentType!, currentOrderId!) == incomingChannelId;
  }

  void clear() {
    currentType = null;
    currentOrderId = null;
  }


}