import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../enums/order_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/package.dart';
import '../../../utils/security_guard.dart';
import '../../../utils/toast.dart';
import '../../../widgets/composes/dialog/membership_fee_dialog.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/do_mystery_screen.dart';
import '../mystery_deal_record/mystery_order_detail_screen.dart';
import '../mystery_deal_record/mystery_payment_screen.dart';
import '../../jury/jury_dispute_entry.dart';
import '../mystery_deal_record/mystery_pending_cancel_flow.dart';
import '../mystery_deal_record/mystery_review_screen.dart';
import '../mystery_deal_record/waiting_mystery_screen.dart';
import 'universal_order_detail_page.dart';

/// 接盲盒通用tab页面(用于接盲盒页面)
class MysteryListTab extends StatefulWidget {
  final MysteryOrderStatus status;
  /// 若設為毫秒數，在首次 [requestRefresh] 之後再延遲觸發一次完整下拉刷新（如從爭議頁返回需列表落後服務端）。
  final int? extraListRefreshAfterMs;

  const MysteryListTab({
    super.key,
    required this.status,
    this.extraListRefreshAfterMs,
  });

  @override
  State<MysteryListTab> createState() => _MysteryListTabState();
}

class _MysteryListTabState extends State<MysteryListTab> with AutomaticKeepAliveClientMixin {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);

  List<MysteryOrder> _dataList = [];
  int _page = 1; // 当前页码

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 50), () {
        if (mounted) {
          _refreshController.requestRefresh();
        }
      });
      if (widget.extraListRefreshAfterMs != null) {
        Future<void>.delayed(
          Duration(milliseconds: widget.extraListRefreshAfterMs!),
              () {
            if (mounted) {
              _onRefresh();
            }
          },
        );
      }
    });
  }

  Future<List<MysteryOrder>> _fetchApi(int page) async {
    final res = await MysteryOrderApi.getMyOrdersByStatus(status:widget.status, page:page);
    if(res == null){
      return [];
    }else{
      return res.data;
    }
  }

  // 下拉刷新逻辑
  void _onRefresh() async {
    try {
      _page = 1;
      var newData = await _fetchApi(_page);

      if (mounted) {
        setState(() {
          _dataList = newData;
        });
        _refreshController.refreshCompleted();


        _refreshController.resetNoData();
      }
    } catch (e) {
      _refreshController.refreshFailed();
    }
  }

  // 上拉加载更多逻辑
  void _onLoading() async {
    try {
      _page++; // 页码 +1
      var newData = await _fetchApi(_page);

      if (mounted) {
        if (newData.isEmpty) {
          _refreshController.loadNoData();
        } else {
          setState(() {
            _dataList.addAll(newData);
          });
          _refreshController.loadComplete();
        }
      }
    } catch (e) {
      _refreshController.loadFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SafeArea(child:  SmartRefresher(
      enablePullDown: true,
      enablePullUp: true,
      controller: _refreshController,
      onRefresh: _onRefresh,
      onLoading: _onLoading,

      header: customHeader(),

      footer: customFooter(),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: _dataList.length,
        separatorBuilder: (c, i) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return UniversalOrderDetailPage(
            order: _dataList[index],
            isPublisher: false,
            actionButtons:
            _buildActionButtons(context, _dataList[index], index),
            onTap: _buildOnTap(context, _dataList[index], index),
          );
        },
      ),
    ));
  }

  List<Widget> _buildActionButtons(BuildContext context, MysteryOrder item, int index) {
    // 1. 申请中 (Applying) -> 取消申请
    if (widget.status == MysteryOrderStatus.applying) {
      return [
        CustomDealButton(
          text: L10n.of(context)!.cancelApply,
          onPressed: () {
            showConfirmDialog(context: context, title: L10n.of(context)!.cancelApply, msg: L10n.of(context)!.sureCancelApply2,
                onConfirm: ()async{_handleCancelApply(item.id, index);});
          },
          color: AppColor.primary,
          isOutlined: false,
        )
      ];
    }

    // 2. 待确认 (executing and confirm)
    else if (widget.status == MysteryOrderStatus.executing) {
      return [
        CustomDealButton(
          text: L10n.of(context)!.contact,
          onPressed: () => _handleConcat(context, item),
          color: AppColor.primary,
          isOutlined: false,
        ),
        // 争议按钮
        if(item.orderStatus == MysteryOrderStatus.confirm.id)
        // 任务完成按钮
          CustomDealButton(
            text: L10n.of(context)!.done,
            onPressed: () => _handleSettleOrder(item, index),
            color: AppColor.primary,
            isOutlined: false,
          )
      ];
    }
    // 待支付
    else if(widget.status == MysteryOrderStatus.pending){
      return [
        CustomDealButton(
          text: L10n.of(context)!.mysteryBuyerGoToStart,
          onPressed:()async{await _onToPay(context, item);},
          color: AppColor.primary,
          isOutlined: false,)
      ];
    }
    return [];
  }

  Function()? _buildOnTap(BuildContext context, MysteryOrder order, int index){
    // 有争议
    if(widget.status == MysteryOrderStatus.debatable){
      return () async{
        context.loaderOverlay.show();
        try {
          final notCompleteFuture = MysteryDebateApi.getDebate(orderId: order.id);
          final dealFuture = MysteryApi.getDealById(id: order.mysteryId);
          final paymentFuture = MysteryPayment.fetchPaymentDetails(orderId: order.id);
          final partner = order.owner;
          if (partner == null) {
            return;
          }
          final pageFuture = JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
            order: order,
            partner: partner,
            isOwner: false,
            notCompletedFuture: notCompleteFuture,
            dealFuture: dealFuture,
            paymentFuture: paymentFuture,
          );
          final payment = await paymentFuture;
          if (!context.mounted || payment == null) {
            return;
          }
          final page = await pageFuture;
          if (!context.mounted) {
            return;
          }
          context.loaderOverlay.hide();
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => page),
          );
        } finally {
          if (context.mounted) {
            context.loaderOverlay.hide();
          }
        }
      };
    }
    else if(widget.status == MysteryOrderStatus.executing){
      return () async{
        context.loaderOverlay.show();
        final res = await Future.wait([
          MysteryOrderApi.getOrderById(orderId: order.id),
          MysteryPayment.fetchPaymentDetails(orderId: order.id),
        ]);
        final newOrder = res[0] as MysteryOrder;
        final payment = res[1] as MysteryPayment;
        if(context.mounted){
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => WaitingMysteryScreen(
                  order: newOrder,
                  partner: newOrder.owner!,
                  isApplicant: true,
                  payment: payment)));
          context.loaderOverlay.hide();
        }
      };
    }
    else if(widget.status == MysteryOrderStatus.rate){
      return ()async{
        try{
          context.loaderOverlay.show();
          final payment = await MysteryPayment.fetchPaymentDetails(orderId: order.id);
          if (context.mounted) {
            final reviewed = await Navigator.push<bool>(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        MysteryReviewScreen(
                            order: order,
                            partner: order.owner!,
                            payment: payment,
                            isOwner: false)));
            if (reviewed == true && mounted) {
              _onRefresh();
            }
          }
        }finally{
          if(context.mounted)context.loaderOverlay.hide();
        }
      };
    }
    else{
      List<Widget>? actions;
      if(widget.status == MysteryOrderStatus.applying){
        actions = [
          CustomDealButton(
            text: L10n.of(context)!.contact,
            onPressed: ()=>onContact(order),
            color: AppColor.primary,
            isOutlined: true,
            textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600),
            sideColor: AppColor.primary.withValues(alpha: 0.45),
          ),
          CustomDealButton(text: L10n.of(context)!.cancelApply, onPressed: ()async{
            showConfirmDialog(context: context, title: L10n.of(context)!.cancelApply, msg: L10n.of(context)!.sureCancelApply2,
                onConfirm: ()async{_handleCancelApply(order.id, index, pop: true);});
          }, color: AppColor.primary, isOutlined: false,
            fontSize: 15,
            height: 50,)
        ];
      }else if(widget.status == MysteryOrderStatus.pending){
        actions = [
          CustomDealButton(
            text: L10n.of(context)!.contact,
            onPressed: ()=>onContact(order),
            color: AppColor.primary,
            isOutlined: true,
            textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600),
            sideColor: AppColor.primary.withValues(alpha: 0.45),
          ),
          CustomDealButton(
            text: L10n.of(context)!.proposeCancelDeal,
            onPressed: ()async=>_onProposeCancelPendingPayment(order),
            color: AppColor.primary,
            isOutlined: false,
            fontSize: 14,
            height: 48,
          ),
          CustomDealButton(
            text: L10n.of(context)!.mysteryBuyerGoToStart,
            onPressed: () async{
              await _onToPay(context, order);
            },
            color: AppColor.secondary,
            isOutlined: false,
            fontSize: 15,
            height: 50,)
        ];
      }
      return () async {
        try{
          context.loaderOverlay.show();
          final dealFuture = MysteryApi.getDealById(id: order.mysteryId);
          final favoriteFuture = MysteryFavoritesApi.checkFavorites(mysteryId: order.mysteryId);
          final favorite = await favoriteFuture;
          final deal = await dealFuture;
          if (!context.mounted) return;
          context.loaderOverlay.hide();
          final refreshed = await Navigator.of(context).push<bool>(
            MaterialPageRoute<bool>(
              builder: (context) => MysteryOrderDetailScreen(
                order: order,
                isPublisher: false,
                isFavorite: favorite,
                deal: deal,
                actions: actions,
              ),
            ),
          );
          if (context.mounted && refreshed == true) {
            _onRefresh();
          }
        }finally{
          if(context.mounted)context.loaderOverlay.hide();
        }
      };
    }
  }

  //  取消申请
  Future<void> _handleCancelApply(int orderId, int index, {bool pop = false}) async {
    try{
      context.loaderOverlay.show();
      final newOrder = await MysteryOrderApi.getOrderById(orderId: orderId);
      final status = MysteryOrderStatus.fromId(newOrder.orderStatus!);
      if(status == MysteryOrderStatus.pending){
        if(!mounted) return;
        AppToast.alert(L10n.of(context)!.cannotCancelApply);
        return;
      }
      await MysteryOrderApi.cancelApply(orderId: orderId);
    }catch(e){
      GetIt.instance.get<Logger>().e(e.toString(), error: e);
    }finally{
      if(mounted)context.loaderOverlay.hide();
    }
    if (mounted) {
      setState(() {
        _dataList.removeAt(index); // 成功后从列表移除
      });
      if(pop) Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar( SnackBar(content: Text(L10n.of(context)!.cancelApply)));
    }
  }

  // 结算订单
  Future<void> _handleSettleOrder(MysteryOrder order, int index) async {
    if (mounted) {
      showPaymentVerifyDialog(
          context: context,
          title: L10n.of(context)!.completeOrder,
          onVerified: (password) async {
            await MysteryOrderApi.settled(orderId: order.id).then((order) {
              if (mounted) {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => DoMysteryScreen(
                      tabIndex: 3,
                    )));
              }
            });
          });
    }

  }

  Future<void> _handleConcat(BuildContext context, MysteryOrder order) async{
    final user =getIt.get<User>();
    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: order.owner!.id,
        applicantId: order.applicantId,
        dealId: order.mysteryId,
        type: OrderType.mystery.name);
    if (context.mounted) {
      context.loaderOverlay.hide();
      SecurityGuard.push(context, MaterialPageRoute(
          builder: (_) => OrderChatScreen(
            conversationUuid: conversation?.uuid,
            type: OrderType.mystery,
            dealId: order.mysteryId,
            partner: order.owner!,
            isOwner: user.id == order.owner!.id,
          )));
    }

  }
  Future<void> _onProposeCancelPendingPayment(MysteryOrder order) async {
    await runProposeCancelPendingMysteryPaymentFlow(
      context: context,
      orderId: order.id,
      onCancelSuccess: () async {
        if (!mounted) return;
        Navigator.of(context).pop(true);
      },
    );
  }
  Future<void> onContact(MysteryOrder order) async{
    final partner = order.owner!;
    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: partner.id,
        applicantId: order.applicantId,
        dealId: order.mysteryId,
        type: OrderType.mystery.name);
    if (mounted) {
      context.loaderOverlay.hide();
      SecurityGuard.push(context, MaterialPageRoute(
          builder: (_) => OrderChatScreen(
            conversationUuid: conversation?.uuid,
            type: OrderType.mystery,
            dealId: order.mysteryId,
            partner: partner,
            isOwner: false,
          )));
    }
  }

  Future<void> _onToPay(BuildContext context, MysteryOrder item) async{
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) =>
            MysteryPaymentScreen(order: item, partner: item.owner!)));
  }
}