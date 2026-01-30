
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
  final String orderId; // payment 中的orderId
  final Partner partner;

  const OrderChatScreen({super.key, required this.type,
    required this.orderId,
    required this.partner});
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
  @override
  void initState() {
    super.initState();
    _messageSubscription = _chatStatus.messageStream.listen((data) {
      // 转换并更新 UI
      _handleIncomingMessage(data);
    });
    _typeUser = types.User(id: _user.id!.toString(), firstName: _user.username);
    _chatStatus.setActiveChat(widget.type, widget.orderId);
    _loadHistory();
    NotificationHandler.readMessage(type: widget.type.name, orderId: widget.orderId);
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
    _chatStatus.clear(); // 离开时清除状态，以便 FCM 恢复弹窗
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
  /*Widget _buildInputBar(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              // 😀 表情
              IconButton(
                icon: const Icon(Icons.emoji_emotions_outlined),
                onPressed: () {},
              ),

              // 输入框（注意：这里不再包圆角）
              Expanded(
                child: TextField(
                  controller: _textController,
                  minLines: 1,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Message',
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),

              // 📎
              IconButton(
                icon: const Icon(Icons.attach_file),
                onPressed: () {},
              ),

              // 📷
              IconButton(
                icon: const Icon(Icons.camera_alt_outlined),
                onPressed: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }*/


  /*Future<void> _loadHistory() async {
    String channelId = _chatStatus.getChannelId(widget.type, widget.orderId);
    DatabaseReference ref = FirebaseDatabase.instance.ref(_chatStatus.getRef(channelId));

    DataSnapshot snapshot = await ref.get();

    if (snapshot.exists) {
      // Firebase 返回的是一个 Map 或 List
      final rawData = snapshot.value as Map<dynamic, dynamic>;

      List<types.Message> history = [];

      rawData.forEach((key, value) {
        final m = Map<String, dynamic>.from(value);
        history.add(types.TextMessage(
          author: types.User(id: m['sender_id'].toString()),
          createdAt: m['timestamp'],
          id: key,
          text: m['content'],
        ));
      });

      // 按照时间排序
      history.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));

      setState(() {
        _messages = history;
      });
    }
  }*/
  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final queries = {
        'type': widget.type.name,
        'order_id': widget.orderId.toString()
      };
      final response = await Api().get(
        path: '/api/chat/message',
        queries: queries
      );

      if (response != null && response.success) {
        // 1. 获取为原始的 dynamic 列表
        final List<dynamic> data = response.data!['messages'];

        // 2. 转换时，通过 map 内部的显式转型处理
        final messages = data.map((json) {
          // 显式转为 Map，防止 _convertToTextMessage 报错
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
  void _listenRealtime() {
    String channelId = _chatStatus.getChannelId(widget.type, widget.orderId);
    // 监听 messages 节点的子元素添加事件
    Query query = FirebaseDatabase.instance
        .ref(_chatStatus.getRef(channelId))
        .limitToLast(1); // 只关注最新的一条

    _fbSubscription = query.onChildAdded.listen((DatabaseEvent event) {
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);

      // 过滤掉自己发的消息（因为发送时 UI 已经手动添加过了）
      if (data['sender_id'].toString() != _user.id.toString()) {
        final msg = types.TextMessage(
          author: types.User(id: data['sender_id'].toString()),
          createdAt: data['timestamp'],
          id: event.snapshot.key!,
          text: data['content'],
        );

        setState(() {
          _messages.insert(0, msg);
        });
      }
    });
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

    // 2. 调用 PHP 接口
    final res = await Api().post(path: 'api/chat/message', payload: {
      'type': widget.type.name,
      'order_id': widget.orderId,
      'content': message.text,
    });
    logger.d(res?.data);
  }
}