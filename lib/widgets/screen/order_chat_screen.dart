
import 'dart:async';

import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';

import '../../enums/order_type.dart';
import '../../l10n/l10n.dart';
import '../../models/partner.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../services/chat_status_service.dart';
import '../../services/notification_handler.dart';
import '../../styles/color.dart';

class OrderChatScreen extends StatefulWidget{

  final OrderType type;
  final String? conversationUuid;
  final int dealId;
  final Partner partner;
  final bool isOwner;

  const OrderChatScreen({
    super.key,
    required this.dealId,
    required this.partner,
    required this.type,
    this.conversationUuid,
    this.isOwner = false,
    });
  @override
  State<StatefulWidget> createState() => _OrderChatScreenState();

}

class _OrderChatScreenState extends State<OrderChatScreen>{
  List<types.Message> _messages = [];
  final User _user = GetIt.instance.get<User>();
  StreamSubscription? _fbSubscription;
  final ChatStatusService _chatStatus = GetIt.instance.get<ChatStatusService>();
  StreamSubscription? _messageSubscription;
  late types.User _typeUser;
   bool _isLoading = false;
  final _textController = TextEditingController();
  String? _conversationUuid;
  @override
  void initState() {
    super.initState();
    _conversationUuid = widget.conversationUuid;
    _messageSubscription = _chatStatus.messageStream.listen((data) {
      // 转换并更新 UI
      _handleIncomingMessage(data);
    });
    _typeUser = types.User(id: _user.id!.toString(), firstName: _user.username);
    _chatStatus.setActiveChat(widget.conversationUuid);
    _loadHistory();
    NotificationHandler.readMessage(conversationUuid: widget.conversationUuid);
    // _listenRealtime();
  }
  void _handleIncomingMessage(Map<String, dynamic> data) {
    // 将 data 转为 flutter_chat_ui 的 types.Message
    final newMessage = types.TextMessage(
      author: types.User(id: data['sender_id']),
      createdAt: int.parse(data['timestamp']),
      id: data['msg_id'],
      text: data['content'],
    );

    setState(() {
      // 1. 插入消息
      _messages.insert(0, newMessage);
      final ids = _messages.map((e) => e.id).toSet();
      _messages.retainWhere((x) => ids.remove(x.id));

      _messages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    });
  }
  @override
  void dispose() {
    _chatStatus.clear();
    _fbSubscription?.cancel();
    _messageSubscription?.cancel();
    _textController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(
        widget.partner.username,
        style: const TextStyle(fontSize: 18.0, color: Colors.white),
      ),
      centerTitle: true,),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Chat(
              emptyState: Center(
                child: Text(L10n.of(context)!.emptyChatTip),
              ),
              messages: _messages,
              onSendPressed: _handleSend,
              user: _typeUser,
              showUserNames: true,
              theme: DefaultChatTheme(
                primaryColor: AppColor.primary,
                inputPadding: EdgeInsets.symmetric(vertical: 14),
                inputMargin: EdgeInsets.fromLTRB(
                    10, 0, 10, 20),
                inputBorderRadius: BorderRadius.all(Radius.circular(30)),
              ),
              l10n:
                  ChatL10nZhCN(inputPlaceholder: L10n.of(context)!.sendMessage),
            ),
    );
  }
  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });
    try {
      Map<String, String>? queries;
      if(_conversationUuid != null){
        queries =  {
          'conversation_uuid': _conversationUuid!
        };
      }
      final response = await Api().get(
        path: '/api/chat/message',
        queries: queries
      );

      if (response != null && response.success) {
        final List<dynamic> data = response.data!['messages'];
        _conversationUuid = response.data!['conversation_uuid'];
        final messages = data.map((json) {
          return _convertToTextMessage(Map<String, dynamic>.from(json));
        }).toList();

        setState(() {
          _messages = messages;
          _messages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading =false;
      });
      print(e);
    }
  }
  types.TextMessage _convertToTextMessage(Map<String, dynamic> json) {
    return types.TextMessage(
      author: types.User(id: json['sender_id'].toString()),
      // 注意：后端存的是毫秒字符串，这里转为 int
      createdAt: int.tryParse(json['timestamp'].toString()),
      id: json['msg_id'] ?? json['id'].toString(),
      text: json['content'],
    );
  }

  void _handleSend(types.PartialText message) async {
    final msgId = DateTime.now().millisecondsSinceEpoch.toString();
    // 1. 立即更新 UI
    final myMsg = types.TextMessage(
      author: _typeUser,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: msgId,
      text: message.text,
    );
    setState(() => _messages.insert(0, myMsg));

    final logger = GetIt.I.get<Logger>();
    var payload;
    if(_conversationUuid== null){
      payload = {
        'type': widget.type.name,
        'deal_id': widget.dealId,
        'owner_id': widget.isOwner ? _user.id : widget.partner.id,
        'applicant_id': !widget.isOwner ? _user.id : widget.partner.id,
        'content': message.text,
      };
    }else{
      payload = {
        'conversation_uuid': _conversationUuid,
        'type': widget.type.name,
        'content': message.text,
      };
    }
    // 2. 调用 PHP 接口
    final res = await Api().post(path: 'api/chat/message', payload: payload);
    if(res?.success ?? false){
      _conversationUuid = res!.data!['conversation_uuid'];
      _chatStatus.setActiveChat(_conversationUuid);

    }
    logger.d(res?.data);
  }
}