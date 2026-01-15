import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart';

import '../main.dart';
import '../models/order.dart';
import '../models/user.dart';
import '../widgets/navigation.dart';
import 'api.dart';
// import 'package:dio/dio.dart';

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
  }

  // 2. 监听消息（前台/后台/完全退出）
  static void _initMessageListeners() {
    // 【前台】当 App 正在运行时收到消息
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async{
      if (dotenv.env['FIREBASE']! == 'true') {
        _logger.i('收到前台消息: ${message.notification?.title}');
        print('消息数据内容: ${message.notification?.body}');
        _logger.i(message.data);
        final type = message.data['type'];
        if(type == 'force_logout'){
          final _user = GetIt.instance.get<User>();
          if(_user.isLoggedIn){
            await _user.logout();
            navigatorKey.currentState?.pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const DealAppLayout(index: 0)),
                  (route) => false,
            );
          }
        }
        RemoteNotification? notification = message.notification;
        AndroidNotification? android = message.notification?.android;

        if (notification != null && android != null) {
          flutterLocalNotificationsPlugin.show(
            notification.hashCode,
            notification.title,
            notification.body,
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
            payload: message.data.toString(), // 传递点击数据
          );
        }
      }
    });


    // 【后台点击】用户点击通知栏消息进入 App
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      if (kDebugMode) print('用户点击通知进入 App: ${message.data}');
      final notification = message.data;
      final noticeId = notification['noticeId'];
      final dealId = notification['deal_id'];
      // 这里可以写跳转逻辑，例如 Navigator.pushNamed(...)
      /*if (!(noticeId == 9 || noticeId == 13)) {
        Order.getDealById(context: context, ids: dealId);
        if (widget.notification.order != null) {
          context.loaderOverlay.show();
          // check for unpublished review
          Review? review = await Order.getReview(recipientId: user.id!, dealId: widget.notification.order!.id);
          if ((widget.notification.order?.acceptStatusId == 29 || widget.notification.order?.statusId == 18) && !(review?.published ?? true)) {
            Partner doer = widget.notification.order!.finalApplicant!;
            Partner dealer = widget.notification.order!.owner!;
            bool isOwner = user.id == dealer.id;
            if (!context.mounted) return;
            context.loaderOverlay.hide();
            genericDialog(
              context: context,
              title: L10n.of(context)!.reviewFirst,
              msg: L10n.of(context)!.checkAfterReview,
              buttonText: L10n.of(context)!.goToReview,
              onDismissed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ReviewScreen(
                      order: widget.notification.order!,
                      partner: isOwner ? doer : dealer,
                      payment: widget.notification.order!.payment,
                      isOwner: isOwner,
                    ),
                  ),
                );
              },
            );
          } else {
            // non-review case
            if (widget.notification.noticeId == 6 && !applied(widget.notification.order?.applicantsId, user.id)) {
              AppToast.alert('您已經取消申請');
            }
            if (!context.mounted) return;
            if (widget.notification.order?.verify == VerifyStatus.warning || widget.notification.order?.verify == VerifyStatus.checking) {
              await Order.getDeclinedDetails(id: widget.notification.order!.id).then((details) {
                context.loaderOverlay.hide();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ClosedDealScreen(
                      order: widget.notification.order!,
                      declinedDetails: details,
                    ),
                  ),
                );
              });
            } else {
              Widget page = await pagePresetByStatus(
                order: widget.notification.order!,
                user: user,
                cancelId: widget.notification.cancelId,
                context: context,
              );
              if (!context.mounted) return;
              context.loaderOverlay.hide();
              if (page is! Container) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => page,
                  ),
                );
              }
            }
          }
        } else {
          // User status case
          context.loaderOverlay.show();
          Map<String, dynamic> resData = await user.fetchDeclinedDetails();
          if (!context.mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => UserInactiveScreen(
                details: resData['declined'],
              ),
            ),
          );
          context.loaderOverlay.hide();
        }
      } else {
        // Go to homepage case
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 0),
          ),
              (route) => false,
        );
      }

      /// To pass the updated number of notifications to bottom nav and app bar
      widget.onRead?.call(
        widget.notification.order != null
            ? await DealNotification.read(
          dealId: widget.notification.order!.id,
          noticeId: widget.notification.noticeId,
        )
            : await DealNotification.read(
      id: widget.notification.id,
      ),
      );
      widget.notification.readAt = DateTime.now();
      setState(() {});*/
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

  static Future<String?> fetchUserToken()async{
    // 获取当前设备的 Token
    String? token = await _fcm.getToken();
    return token;
  }
}