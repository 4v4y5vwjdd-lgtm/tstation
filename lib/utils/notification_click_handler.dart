
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import '../enums/order_type.dart';
import '../enums/user_member_status.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/deal_report.dart';
import '../models/listing_blind_box_summary.dart';
import '../models/mystery_report.dart';
import '../models/order.dart';
import '../models/refund_detail.dart';
import '../models/system_notification.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/idle_goods_screen/idle_goods_main_screen.dart';
import '../screens/idle_goods_screen/profile/mine_product_owner_action_bar.dart';
import '../screens/idle_goods_screen/profile/mine_provider.dart';
import '../screens/idle_market/idle_market_product_detail_screen.dart';
import '../screens/order/apis/mystery_api.dart';
import '../screens/jury/jury_invitation_action_screen.dart';
import '../screens/jury/jury_party_case_screen.dart';
import '../screens/jury/jury_party_consent_action_screen.dart';
import '../services/api.dart';
import '../widgets/screen/refund_failed_screen.dart';
import '../widgets/screen/report_result_screen.dart';
import '../widgets/screen/web_screen.dart';
import 'common.dart';
import 'deal.dart';
import 'order_route_helper.dart';
import 'product_repository.dart';
import 'toast.dart';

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
    NOTIFIABLE_TYPE_JURY_INVITE: _handleJuryNotification,
    'jury_vote_reminder':_handleJuryNotification,
    NOTIFIABLE_TYPE_JURY_PARTY_CONSENT: _handleJuryNotification,
    NOTIFIABLE_TYPE_JURY_CASE_VERDICT: _handleJuryNotification,
    NOTIFIABLE_TYPE_MEETING_SCHEDULE: _handleMeeting,
    NOTIFIABLE_TYPE_TASK_REMINDER: _handleTaskReminder,
    NOTIFIABLE_TYPE_SYSTEM: _handleWebview, // 产品
    NOTIFIABLE_TYPE_MANUAL_PUSH: _handleManualPush, // 最新消息
    NOTIFIABLE_TYPE_ACTIVITY: _handleManualPush, // 活动通知也走这个逻辑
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
    // TODO 更新为最新的身份审核界面

  }

  Future<void> _handleTaskReminder(SystemNotification notification)async{
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      return;
    }
    ctx.loaderOverlay.show();
    final res = await Api().get(path: 'api/user/task');
    if(!ctx.mounted)return;
    ctx.loaderOverlay.hide();
    if(res?.success ?? false){
      final url = res!.data!['url'];
      pushScreen(ctx, WebScreen(approvalUrl: url, title: L10n.of(ctx)!.taskCenter));
    }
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

  Future<void> _handleJuryNotification(SystemNotification notification) async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      return;
    }

    final Route<void>? route = switch (notification.notifiableType) {
      NOTIFIABLE_TYPE_JURY_INVITE => MaterialPageRoute<void>(
        builder: (context) => JuryInvitationActionScreen(systemNotification: notification),
      ),
      'jury_vote_reminder' => MaterialPageRoute<void>(
        builder: (context) => JuryInvitationActionScreen(systemNotification: notification),
      ),
      NOTIFIABLE_TYPE_JURY_PARTY_CONSENT => MaterialPageRoute<void>(
        builder: (context) => JuryPartyConsentActionScreen(systemNotification: notification),
      ),
      NOTIFIABLE_TYPE_JURY_CASE_VERDICT => _juryCaseVerdictRoute(notification),
      _ => null,
    };
    if (route == null) {
      return;
    }
    await Navigator.of(ctx).push<void>(route);
  }

  Route<void>? _juryCaseVerdictRoute(SystemNotification notification) {
    final ad = notification.actionData;
    if (ad == null) {
      return null;
    }
    final kind = ad['kind']?.toString() ?? 'deal';
    if (kind == 'mystery') {
      final raw = ad['mystery_order_id'];
      final orderId = raw is int ? raw : int.tryParse('$raw');
      if (orderId == null || orderId < 1) {
        return null;
      }
      return MaterialPageRoute<void>(
        builder: (context) => JuryPartyCaseScreen.mystery(mysteryOrderId: orderId),
      );
    }
    final raw = ad['deal_id'];
    final dealId = raw is int ? raw : int.tryParse('$raw');
    if (dealId == null || dealId < 1) {
      return null;
    }
    return MaterialPageRoute<void>(
      builder: (context) => JuryPartyCaseScreen.deal(dealId: dealId),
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
    final ctx = navigatorKey.currentContext;
    if (ctx == null || !ctx.mounted) {
      return;
    }
    ctx.loaderOverlay.show();
    final res = await Api().get(path: 'api/meeting/info/${notification.notifiableId}');
    if(!ctx.mounted)return;
    ctx.loaderOverlay.hide();
    if(res?.success ?? false){
      final type = res!.data!['meeting']['schedule_type'];
      final orderId = res.data!['meeting']['schedule_id'];
      if(type == OrderType.mystery.name){
        await OrderRouteHelper.navigatorByStatus(orderId: orderId);

      }else{
        // Deal
        ctx.loaderOverlay.show();
        final user = getIt.get<User>();
        final Order order  = await Order.getDealById(context: ctx, ids: orderId);
        if(!ctx.mounted)return;
        final page = await pagePresetByStatus(order: order, user: user, context: ctx, cancelId: order.cancelId);
        if(!ctx.mounted)return;
        pushScreen(ctx, page);
        ctx.loaderOverlay.hide();
      }
    }else{
      AppToast.alert(L10n.of(ctx)!.unknownError);
    }
  }

  Future<void> _handleWebview(SystemNotification notification) async{
    final isProduct = notification.actionData?['url'] == '/my-products';
    if(isProduct){
      if(notification.notifiableId == null){
        AppToast.alert(L10n.of(navigatorKey.currentContext!)!.failedDeal2);
        return;
      }
      final product = await ProductRepository.fetchDetail(notification.notifiableId!);
      if(product == null){
        AppToast.alert(L10n.of(navigatorKey.currentContext!)!.failedDeal2);
        return;
      }

      final context = navigatorKey.currentContext;
      if(context == null || !context.mounted)return;
      final res = await pushScreen(context,
        ChangeNotifierProvider.value(
          value: getIt<MineProvider>(),
          child: IdleMarketProductDetailScreen(
            productId: product.id,
            ownerActionBar: MineProductOwnerActionBar.maybeFor(product),
          ),
        ),
      );
      if(res == true && context.mounted){
        pushReplaceScreen(context, IdleGoodsMainScreen(initTab: MainTab.profile,));
      }
    }
  }

  Future<void> _handleManualPush(SystemNotification notification)async{
    final context = navigatorKey.currentContext;
    if(context == null || !context.mounted)return;

    final path = notification.actionData?['path'];
    if(path == null) {

      return;
    }
    if(path.startsWith('http') || path.startsWith('https')) {

      pushScreen(navigatorKey.currentContext!, WebScreen(approvalUrl: path,
          title: L10n.of(navigatorKey.currentContext!)!.timeTrading));
      return;
    }
    await OrderRouteHelper.navigateToInternalPage(path);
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