import 'dart:async';

import '../enums/order_type.dart';

class ChatStatusService {
  String? _conversationUuid;
  final _messageStreamController = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get messageStream => _messageStreamController.stream;
  // 收到消息时，调用这个方法发往流
  void notifyNewMessage(Map<String, dynamic> data) {
    _messageStreamController.add(data);
  }

  void setActiveChat(String? conversationUuid) {
    _conversationUuid = conversationUuid;
  }

  bool isCurrentChat(String conversationUuid) {

    return _conversationUuid == conversationUuid;
  }

  void clear() {
    _conversationUuid = null;
  }


}