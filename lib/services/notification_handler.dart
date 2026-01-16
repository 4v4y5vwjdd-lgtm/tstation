
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../enums/verify_status.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/deal_notification.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../screens/user_profile/deal_record/review_screen.dart';
import '../screens/user_profile/deal_record/static_records/closed_deal_screen.dart';
import '../screens/user_profile/user_inactive_screen.dart';
import '../utils/deal.dart';
import '../utils/dialog.dart';
import '../utils/toast.dart';
import '../widgets/navigation.dart';




class NotificationHandler{
  static const  TYPE_LOGOUT = 'force_logout';
  static const TYPE_DEAL = 'deal';
  static const TYPE_MYSTERY = 'mystery';
  static User get _user => GetIt.instance.get<User>();
  static Logger get _logger => GetIt.instance.get<Logger>();
  static BuildContext? get _context => navigatorKey.currentContext;
  static Future<void> handle(Map<String, dynamic> data) async{
    final String type = data['type'];
    final int noticeId = int.parse(data['notice_id']);
    if(type == TYPE_LOGOUT){
      if(_user.isLoggedIn){
        await _user.logout();
        _pushAndRemoveUntil(const DealAppLayout(index: 0));
      }
    }

    if(type == TYPE_DEAL){
      final notice = await DealNotification.getNotification(noticeId: noticeId);
      if(notice != null){
        _handlerDeal(notice);
      }else{
        _logger.e('Notification is NULL');
      }
    }

  }


  static void _pushPage(Widget page) {
    navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => page));
  }

  static void _pushAndRemoveUntil(Widget page) {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => page), (route) => false,
    );
  }

  static void _handlerDeal(DealNotification notification) async{
    final context = _context;
    if (context == null) return;
    if (!(notification.noticeId == 9 || notification.noticeId == 13)) {
        if (notification.order != null) {
          context.loaderOverlay.show();
          // check for unpublished review
          Review? review = await Order.getReview(recipientId: _user.id!, dealId: notification.order!.id);
          if ((notification.order?.acceptStatusId == 29 || notification.order?.statusId == 18) && !(review?.published ?? true)) {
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
            if (notification.noticeId == 6 && !applied(notification.order?.applicantsId, _user.id)) {
              AppToast.alert('您已經取消申請');
            }
            if (!context.mounted) return;
            if (notification.order?.verify == VerifyStatus.warning || notification.order?.verify == VerifyStatus.checking) {
              await Order.getDeclinedDetails(id: notification.order!.id).then((details) {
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

  static Future<void> _markAsRead(DealNotification notification) async {
    if (notification.order != null) {
      await DealNotification.read(dealId: notification.order!.id, noticeId: notification.noticeId);
    } else {
      await DealNotification.read(id: notification.id);
    }
    notification.readAt = DateTime.now();
  }
}
