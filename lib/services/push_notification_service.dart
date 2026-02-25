import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import '../enums/order_type.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/user.dart';
import 'api.dart';
import 'chat_status_service.dart';
import 'notification_handler.dart';

final _logger = GetIt.instance.get<Logger>();
class PushNotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  // 1. 初始化入口
  static Future<void> initialize() async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    }

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      if (kDebugMode) print('用户授予了通知权限');
      // 初始化消息监听
      _initMessageListeners();
    }

    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      NotificationHandler.handle(initialMessage.data);
    }
  }

  // 2. 监听消息（前台/后台/完全退出）
  static void _initMessageListeners() {
    // 【前台】当 App 正在运行时收到消息
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async{
      print('${message.data}');
      final chatStatus = GetIt.instance.get<ChatStatusService>();
      if (dotenv.env['FIREBASE']! == 'true') {
        final type = message.data['type'];
        if(type == NotificationHandler.TYPE_LOGOUT){
          NotificationHandler.handle(message.data);
        }
        if(type == NotificationHandler.TYPE_CHAT_MESSAGE){
          String orderId = message.data['order_id'];
          OrderType type = OrderType.fromString(message.data['order_type']);
          String channelId = chatStatus.getChannelId(type, orderId);
          if(!chatStatus.isCurrentChat(channelId)){
            showLocalNotification(message);
          }else{
            chatStatus.notifyNewMessage(message.data);
            NotificationHandler.readMessage(type: type.name, orderId: orderId); // 将信息标为已读
            NotificationHandler.clearBadge();
          }
        }else{
          showLocalNotification(message);
        }
      }
    });


    // 【后台点击】用户点击通知栏消息进入 App
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      final notification = message.data;
      if (dotenv.env['FIREBASE']! == 'true') {
        NotificationHandler.handle(notification);
        NotificationHandler.clearBadge();
      }
    });

    // 【Token 刷新】监听 Token 变动
    _fcm.onTokenRefresh.listen((newToken) {
      uploadToken(newToken);
    });
  }

  // 3. 上传 Token 到 Laravel 后端
  static Future<void> uploadToken(String token) async {
    try {
      final user = GetIt.instance.get<User>();
      if(user.isLoggedIn){
        user.fcm_token = token;
      }
      await Api().post(path: '/api/user/fcm-token', payload: {
        'fcm_token': token
      });
    } catch (e) {
      if (kDebugMode) print('Token 上传失败: $e');
    }
  }

  static void showLocalNotification(RemoteMessage message){
    RemoteNotification? notification = message.notification;
    AndroidNotification? android = message.notification?.android;

    if (notification != null && android != null) {
      flutterLocalNotificationsPlugin.show(
        notification.hashCode,
        message.data['title']?? notification.title,
         message.data['content'] ?? notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            icon: android.smallIcon,
            importance: Importance.max,
            priority: Priority.high,
            fullScreenIntent: true, // 可选：增加提醒强度
          ),
        ),
        payload: jsonEncode(message.data), // 传递点击数据
      );
    }
  }

  static Future<String?> fetchUserToken()async{
    // 获取当前设备的 Token
    String? token = await _fcm.getToken();
    return token;
  }


  static Future<void> deleteToken()async{
   await _fcm.deleteToken();
  }



}