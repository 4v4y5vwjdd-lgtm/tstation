import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../enums/order_type.dart';
import '../enums/verify_status.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/cancellation.dart';
import '../models/chat_conversation.dart';
import '../models/deal_notification.dart';
import '../models/mystery_deal.dart';
import '../models/mystery_not_complete.dart';
import '../models/mystery_order.dart';
import '../models/mystery_payment.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/review.dart';
import '../models/system_notification.dart';
import '../models/user.dart';
import '../screens/order/apis/mystery_api.dart';
import '../screens/order/apis/mystery_debate_api.dart';
import '../screens/user_profile/deal_record/do_mystery_screen.dart';
import '../screens/user_profile/deal_record/post_mystery_screen.dart';
import '../screens/user_profile/deal_record/review_screen.dart';
import '../screens/user_profile/deal_record/static_records/closed_deal_screen.dart';
import '../screens/user_profile/mystery_deal_record/cancelled_mystery_screen.dart';
import '../screens/jury/jury_dispute_entry.dart';
import '../screens/user_profile/user_inactive_screen.dart';
import '../utils/deal.dart';
import '../utils/dialog.dart';
import '../utils/notification_click_handler.dart';
import '../utils/order_route_helper.dart';
import '../utils/toast.dart';
import '../widgets/navigation.dart';
import '../widgets/screen/order_chat_screen.dart';
import 'api.dart';

class NotificationHandler {
  static const TYPE_LOGOUT = 'force_logout';
  static const TYPE_DEAL = 'deal';
  static const TYPE_MYSTERY = 'mystery';
  static const TYPE_CHAT_MESSAGE = 'chatMessage';
  static const TYPE_SYSTEM = 'system';

  static User get _user => GetIt.instance.get<User>();

  static Logger get _logger => GetIt.instance.get<Logger>();

  static BuildContext? get _context => navigatorKey.currentContext;

  // 暂存冷启动期间点击的通知数据
  static final List<Map<String, dynamic>> _pendingPayloads = [];

  /// 点击通知的统一入口
  static void onNotificationClicked(Map<String, dynamic> data) {
    // 检查全局变量：是否已经加载完成
    if (Global.initialized) {
      handle(data);
    } else {
      _pendingPayloads.add(data);
    }
  }

  /// 由 SplashScreen 调用的释放函数
  static void releasePendingNotifications() {
    if (_pendingPayloads.isNotEmpty) {
      // 循环处理积压的所有通知
      for (var data in _pendingPayloads) {
        _logger.d(data);
        handle(data);
      }
      // 处理完清空，防止重复跳转
      _pendingPayloads.clear();
    }
  }

  static Future<void> handle(Map<String, dynamic> data) async {
    final String type = data['type'];

    if (type == TYPE_LOGOUT) {
      if (_user.isLoggedIn) {
        _pushAndRemoveUntil(const DealAppLayout(index: 0));
        await _user.logout();
      }
    }

    if (type == TYPE_DEAL) {
      final int noticeId = int.parse(data['notice_id']);
      final notice = await DealNotification.getNotification(noticeId: noticeId);
      if (notice != null) {
        _handlerDeal(notice);
      } else {
        _logger.e('Notification is NULL');
      }
    }

    if (type == TYPE_MYSTERY) {
      final int noticeId = int.parse(data['notice_id']);
      final notice = await DealNotification.getNotification(noticeId: noticeId);
      _logger.i(notice);
      if (notice == null) {
        return;
      }
      MysteryOrder order = notice!.order as MysteryOrder;
      final noticeId2 = notice.noticeId;

      switch (noticeId2) {
        case 1:
          // 有新的接单者
          _pushPage(PostMysteryScreen(tabIndex: 1));
          break;
        /*case 2:
        // 选中待支付
          _pushPage(DoMysteryScreen(tabIndex: 1));
          break;
        case 3:
        // 任务完成待确认
          _pushPage(DoMysteryScreen(tabIndex: 2));
          break;
        case 4:
        // 任务完成待评价
          _pushPage(PostMysteryScreen(tabIndex: 3));
          break;*/
        case 5:
          final isOwner = order.applicantId == _user.id;
          final page = isOwner
              ? PostMysteryScreen(tabIndex: 3)
              : DoMysteryScreen(tabIndex: 3);
          _pushPage(page);
        case 7:
        case 8:
          // 接单者取消任务
          final res = await Future.wait([
            MysteryPayment.fetchPaymentDetails(orderId: order!.id),
            Cancellation.fetchByOrderId(orderId: order.id)
          ]);
          final payment = res[0] as MysteryPayment;
          final cancellation = res[1] as Cancellation;

          _pushPage(CancelledMysteryScreen(
              order: order,
              payment: payment,
              cancellation: cancellation,
              userId: _user.id!));
          // CancelledMysteryScreen()
          // 发单者取消任务
          break;
        case 11:
          // 任务提醒
          _pushPage(DoMysteryScreen(tabIndex: 2));
          break;
        //未完成待回应
        case 10:
        case 12:
          final res = await Future.wait([
            MysteryDebateApi.getDebate(orderId: order!.id),
            MysteryApi.getDealById(id: order.mysteryId),
            MysteryPayment.fetchPaymentDetails(orderId: order.id)
          ]);
          final notCompleted = res[0] as MysteryNotComplete;
          final deal = res[1] as MysteryDeal;
          final payment = res[2] as MysteryPayment?;
          if (payment == null) break;
          final replyPage =
              await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
            order: order,
            partner: order.applicant!,
            notCompleted: notCompleted,
            isOwner: true,
            deal: deal,
            payment: payment,
          );
          _pushPage(replyPage);
          break;

        case 16:
          break;
        default:
          OrderRouteHelper.navigatorByStatus(orderId: order.id);
          break;
      }
      _markAsRead(notice, mystery: true);
    }

    if (type == TYPE_CHAT_MESSAGE) {
      final id = int.parse(data['sender_id']);
      final type = OrderType.fromString(data['order_type']);
      final uuid = data['conversation_uuid'];
      final res = await Future.wait([
        Partner.fetchPartnerById(id),
        ChatConversation.fetchChatByUuid(uuid)
      ]);
      final partner = res[0] as Partner?;
      final conversation = res[1] as ChatConversation?;
      _pushPage(OrderChatScreen(
        conversationUuid: conversation?.uuid,
        type: type,
        dealId: conversation!.dealId,
        partner: partner!,
        isOwner: _user.id == conversation.ownerId,
      ));
    }

    if (type == TYPE_SYSTEM) {
      final int notificationId = int.parse(data['notice_id']);
      NotificationClickHandler().handleSystemClick(
          notificationId: notificationId,
          onRead: (notification) {
            _markSystemAsRead(notification);
          });
    }
  }

  static void _pushPage(Widget page) {
    navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => page));
  }

  static void _pushAndRemoveUntil(Widget page) {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => page),
      (route) => false,
    );
  }

  static void _handlerDeal(DealNotification notification) async {
    final context = _context;
    if (context == null) return;
    if (!(notification.noticeId == 9 || notification.noticeId == 13)) {
      if (notification.order != null) {
        context.loaderOverlay.show();
        // check for unpublished review
        Review? review = await Order.getReview(
            recipientId: _user.id!, dealId: notification.order!.id);
        if ((notification.order?.acceptStatusId == 29 ||
                notification.order?.statusId == 18) &&
            !(review?.published ?? true)) {
          Partner doer = notification.order!.finalApplicant!;
          Partner dealer = notification.order!.owner!;
          bool isOwner = _user.id == dealer.id;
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
                    order: notification.order!,
                    partner: isOwner ? doer : dealer,
                    payment: notification.order!.payment,
                    isOwner: isOwner,
                  ),
                ),
              );
            },
          );
        } else {
          // non-review case
          if (notification.noticeId == 6 &&
              !applied(notification.order?.applicantsId, _user.id)) {
            AppToast.alert(L10n.of(context)!.canceledApply);
          }
          if (!context.mounted) return;
          if (notification.order?.verify == VerifyStatus.warning ||
              notification.order?.verify == VerifyStatus.checking) {
            await Order.getDeclinedDetails(id: notification.order!.id)
                .then((details) {
              context.loaderOverlay.hide();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ClosedDealScreen(
                    order: notification.order!,
                    declinedDetails: details,
                  ),
                ),
              );
            });
          } else {
            Widget page = await pagePresetByStatus(
              order: notification.order!,
              user: _user,
              cancelId: notification.cancelId,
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
        Map<String, dynamic> resData = await _user.fetchDeclinedDetails();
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
    _markAsRead(notification);
  }

  static void readMessage({required String? conversationUuid}) {
    if (conversationUuid == null) return;
    final queries = {'conversation_uuid': conversationUuid};
    unawaited(
        Api().get(path: 'api/chat/read', queries: queries)?.catchError((error) {
      _logger.e(
        error.toString(),
        error: error,
      );
    }));
  }

  static Future<void> _markAsRead(DealNotification notification,
      {bool mystery = false}) async {
    if (notification.order != null) {
      await DealNotification.read(
          dealId: notification.order!.id,
          noticeId: notification.noticeId,
          mystery: mystery);
    } else {
      await DealNotification.read(id: notification.id, mystery: mystery);
    }
    notification.readAt = DateTime.now();
  }

  static Future<void> _markSystemAsRead(SystemNotification notification) async {
    SystemNotification.read(id: notification.id);
    notification.readAt = DateTime.now();
  }

  static Future<void> clearBadge() async {
    if (Platform.isIOS) {
      try {
        const platform = MethodChannel('badgeChannel/badge');
        await platform.invokeMethod('clearBadge');
      } catch (e) {
        debugPrint('清除角标失败: $e');
      }
    }
    // Android 通常只需取消所有通知栏消息
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}
