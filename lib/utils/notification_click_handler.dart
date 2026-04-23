
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../main.dart';
import '../models/deal_report.dart';
import '../models/mystery_deal.dart';
import '../models/mystery_report.dart';
import '../models/order.dart';
import '../models/refund_detail.dart';
import '../models/system_notification.dart';
import '../models/user.dart';
import '../models/user_verify_data.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/order/apis/mystery_api.dart';
import '../screens/user_profile/transaction_record/user_verify_screen.dart';
import '../screens/user_profile/transaction_record/verify_confirm_screen.dart';
import '../screens/jury/jury_invitation_action_screen.dart';
import '../screens/jury/jury_party_consent_action_screen.dart';
import '../widgets/screen/refund_failed_screen.dart';
import '../widgets/screen/report_result_screen.dart';

class NotificationClickHandler{
  // 单例，方便全局调用
  static final NotificationClickHandler _instance = NotificationClickHandler._internal();
  factory NotificationClickHandler() => _instance;
  NotificationClickHandler._internal();

  final _logger = getIt.get<Logger>();

  Map<String, Future<void> Function(SystemNotification)> get handlers => {
    NOTIFIABLE_TYPE_DEAL_REPORT: _handleDealReport,
    NOTIFIABLE_TYPE_USER_VERIFY: _handleUserVerify,
    NOTIFIABLE_TYPE_REFUND: _handleRefund,
    NOTIFIABLE_TYPE_MYSTERY_REPORT: _handleMysteryReport,
    NOTIFIABLE_TYPE_JURY_INVITE: _handleJuryInvite,
    NOTIFIABLE_TYPE_JURY_PARTY_CONSENT: _handleJuryPartyConsent,
    NOTIFIABLE_TYPE_MEETING_SCHEDULE: _handleMeeting,
    // 以后新增直接加这里
  };

  Future<void> handleSystemClick({
    SystemNotification? systemNotification,
    int? notificationId,
    Function(SystemNotification)? onRead
  }) async {
    SystemNotification notification;
    // 获取system notification
    if(systemNotification != null){
      notification = systemNotification;
    }else if(notificationId != null){
      final noti = await SystemNotification.getNotification(notificationId);
      if(noti != null){
        notification = noti;
      }else{
        return;
      }
    }else{
      _logger.e('没有可用数据');
      return;
    }

    // 处理事件
    final handler = handlers[notification.notifiableType];
    if(handler != null){
      await handler(notification);
    }else{
      _logger.e('未处理的通知类型: ${notification.notifiableType}');
    }

    onRead?.call(notification);
  }

  Future<void> _handleRefund(SystemNotification notification) async{
    final context = navigatorKey.currentContext;
    if(context == null)return;
    context.loaderOverlay.show();
    final refundDetail = await RefundDetail.getDetail(refundId: notification.notifiableId!);
    if(refundDetail == null || !context.mounted){
      if(context.mounted)context.loaderOverlay.hide();
      return;
    }
    context.loaderOverlay.hide();
    final user = getIt.get<User>();
    Navigator.of(context).push(MaterialPageRoute(builder: (_)=>RefundFailedScreen(refundDetail: refundDetail,notification: notification ,userId: user.id!)));
  }

  Future<void> _handleUserVerify(SystemNotification notification)async{
    final context = navigatorKey.currentContext;
    if(context == null)return;
    context.loaderOverlay.show();
    final model = await  UserVerifyData.fetchVerifyById(id: notification.notifiableId!);
    if(model == null || !context.mounted){
      if(context.mounted)context.loaderOverlay.hide();
      return;
    }
    context.loaderOverlay.hide();
    Navigator.of(context).push(MaterialPageRoute(builder: (_)=>VerifyConfirmScreen(model: model, errorMessage: notification.notice,
      returnEdit: (){
        _pushPage(UserVerifyScreen());
      },
    )));
  }

  Future<void> _handleDealReport(SystemNotification notification)async{
    navigatorKey.currentContext?.loaderOverlay.show();
    final dealReport = await DealReport.getReport(notification.notifiableId!);
    if(dealReport == null || navigatorKey.currentContext == null || !navigatorKey.currentContext!.mounted){
      navigatorKey.currentContext?.loaderOverlay.hide();
      return;
    }
    final order = await Order.getDealById(context: navigatorKey.currentContext!, ids: dealReport.dealId);
    navigatorKey.currentContext?.loaderOverlay.hide();
    _pushPage(ReportResultScreen(order: order, dealReport: dealReport,));
  }

  Future<void> _handleJuryInvite(SystemNotification notification) async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      return;
    }
    await Navigator.of(ctx).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => JuryInvitationActionScreen(systemNotification: notification),
      ),
    );
  }

  Future<void> _handleJuryPartyConsent(SystemNotification notification) async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      return;
    }
    await Navigator.of(ctx).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => JuryPartyConsentActionScreen(systemNotification: notification),
      ),
    );
  }

  Future<void> _handleMysteryReport(SystemNotification notification)async{
    navigatorKey.currentContext?.loaderOverlay.show();
    final dealReport = await MysteryReport.getReport(notification.notifiableId!);
    if(dealReport == null || navigatorKey.currentContext == null || !navigatorKey.currentContext!.mounted){
      navigatorKey.currentContext?.loaderOverlay.hide();
      return;
    }
    final order = await MysteryApi.getDealById(id: dealReport.mysteryId);
    navigatorKey.currentContext?.loaderOverlay.hide();
    _pushPage(ReportResultScreen(order: order, mysteryReport: dealReport,));
  }

  /// 面交通知点击事件
  Future<void> _handleMeeting(SystemNotification notification) async{

  }
  void _pushPage(Widget page){
    if(navigatorKey.currentContext == null)return;
    final context = navigatorKey.currentContext;
    if (!context!.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }
}