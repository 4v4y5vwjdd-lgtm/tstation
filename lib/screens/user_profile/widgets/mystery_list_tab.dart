import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/not_completed.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../../payment_method_screen.dart';
import '../deal_record/application_selection/mystery_accept_screen.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/payment_process_detail_screen.dart';
import '../mystery_deal_record/mystery_not_complete_screen.dart';
import '../mystery_deal_record/mystery_order_detail_screen.dart';
import '../mystery_deal_record/mystery_payment_screen.dart';
import '../mystery_deal_record/mystery_reply_screen.dart';
import '../mystery_deal_record/mystery_review_screen.dart';
import '../mystery_deal_record/waiting_mystery_screen.dart';
import 'universal_order_detail_page.dart';

/// 接盲盒通用tab页面(用于接盲盒页面)
class MysteryListTab extends StatefulWidget {
  final MysteryOrderStatus status;
  const MysteryListTab({super.key, required this.status});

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
          // 如果没有新数据，告诉控制器“没有更多数据了”
          _refreshController.loadNoData();
        } else {
          setState(() {
            _dataList.addAll(newData); // 追加数据
          });
          _refreshController.loadComplete(); // 结束加载状态
        }
      }
    } catch (e) {
      _refreshController.loadFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SmartRefresher(
      enablePullDown: true, // 开启下拉刷新
      enablePullUp: true,   // 开启上拉加载
      controller: _refreshController,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      // 自定义头部 (可选)
      header: const ClassicHeader(
        idleText: "下拉刷新",
        releaseText: "松开刷新",
        refreshingText: "正在刷新...",
        completeText: "刷新完成",
      ),
      // 自定义底部 (可选)
      footer: CustomFooter(
        builder: (BuildContext context, LoadStatus? mode) {
          Widget body;
          if (mode == LoadStatus.idle) {
            body = const Text("上拉加载更多");
          } else if (mode == LoadStatus.loading) {
            body = const CircularProgressIndicator();
          } else if (mode == LoadStatus.failed) {
            body = const Text("加载失败！点击重试！");
          } else if (mode == LoadStatus.canLoading) {
            body = const Text("松手加载更多");
          } else {
            body = const Text("--- 我是有底线的 ---");
          }
          return SizedBox(
            height: 55.0,
            child: Center(child: body),
          );
        },
      ),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),// 强制可以滚动
        padding: const EdgeInsets.all(16),
        itemCount: _dataList.length,
        separatorBuilder: (c, i) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          return UniversalOrderDetailPage(
            order: _dataList[index],
            isPublisher: false,
            actionButtons:
                _buildActionButtons(context, _dataList[index], index),
            onTap: _buildOnTap(context, _dataList[index]),
          );
        },
      ),
    );
  }

  List<Widget> _buildActionButtons(BuildContext context, MysteryOrder item, int index) {
    // 1. 申请中 (Applying) -> 取消申请
    if (widget.status == MysteryOrderStatus.applying) {
      return [
        OutlinedButton(
          onPressed: () {
            // 取消申请
            _handleCancelApply(item.id, index);
          },
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            side: const BorderSide(color: Colors.grey),
          ),
          child: const Text('取消申请', style: TextStyle(color: Colors.black54)),
        ),
      ];
    }

    // 2. 待确认 (executing and settlement) -> 结算 + 争议
    else if (widget.status == MysteryOrderStatus.executing) {
      return [
        // 争议按钮
        if(item.orderStatus == MysteryOrderStatus.confirm.id)
          OutlinedButton(
            onPressed: () async {
              MysteryDeal deal = await MysteryApi.getDealById(id: item.mysteryId);
              if(context.mounted ) {
                Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (context) =>MysteryNotCompleteScreen(order: item, deal: deal,)
                    )
                );
              }
            },
            style: OutlinedButton.styleFrom(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              side:  BorderSide(color: Colors.red),
            ),
            child:  Text(L10n.of(context)!.notComplete),
          ),
        const SizedBox(width: 8),
        // 任务完成按钮
        ElevatedButton(
          onPressed: () {
            _handleSettleOrder(item, index);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          ),
          child: const Text('确认完成'),
        ),
      ];
    }
    // 待支付
    else if(widget.status == MysteryOrderStatus.pending){
      return [OutlinedButton(
        onPressed: () {
          // 支付
          Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => MysteryPaymentScreen(
                    order: item, partner: item.owner!)));
          },
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          side: const BorderSide(color: Colors.grey),
        ),
        child: const Text('确认支付', style: TextStyle(color: Colors.black54)),
      ),];
    }
    return [];
  }

  Function()? _buildOnTap(BuildContext context, MysteryOrder order){
    // 有争议
    if(widget.status == MysteryOrderStatus.debatable){
      return () async{
        context.loaderOverlay.show();
        try{
          final notCompleteFuture =  MysteryDebateApi.getDebate(orderId: order.id);
          final dealFuture =  MysteryApi.getDealById(id: order.mysteryId);
          final notComplete = await notCompleteFuture;
          final deal = await dealFuture;
          if(context.mounted) {
            context.loaderOverlay.hide();
            Navigator.of(context).push(
                MaterialPageRoute(builder: (context) =>
                    MysteryReplyScreen(order: order,
                      partner: deal.owner!,
                      notCompleted: notComplete,
                      isOwner: false,
                      deal: deal,))
            );
          }
        }finally{
          if(context.mounted)context.loaderOverlay.hide();
        }
      };
    }
    else if(widget.status == MysteryOrderStatus.executing){
      return () async{
        final payment = await MysteryPayment.fetchPaymentDetails(orderId: order.id);
        if(context.mounted){
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => WaitingMysteryScreen(
                  order: order,
                  partner: order.owner!,
                  isApplicant: true,
                  payment: payment)));
        }
      };
    }else if(widget.status == MysteryOrderStatus.completed){
      return ()async{
        try{
          context.loaderOverlay.show();
          final payment = await MysteryPayment.fetchPaymentDetails(orderId: order.id);
          if (context.mounted) {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        MysteryReviewScreen(
                            order: order,
                            partner: order.owner!,
                            payment: payment,
                            isOwner: false)));
          }
        }finally{
          if(context.mounted)context.loaderOverlay.hide();
        }
      };
    }
    else{
      return () async {
        try{
          context.loaderOverlay.show();
          final dealFuture = MysteryApi.getDealById(id: order.mysteryId);
          final favoriteFuture = MysteryFavoritesApi.checkFavorites(mysteryId: order.mysteryId);
          final favorite = await favoriteFuture;
          final deal = await dealFuture;
          if (context.mounted) {
            Navigator.of(context).push(
                MaterialPageRoute(builder: (context) =>
                    MysteryOrderDetailScreen(order: order,
                      isPublisher: false,
                      isFavorite: favorite,
                      deal: deal,))
            );
          }
        }finally{
          if(context.mounted)context.loaderOverlay.hide();
        }
      };
    }
  }

  //  取消申请
  Future<void> _handleCancelApply(int orderId, int index) async {
    try{
      context.loaderOverlay.show();
      await MysteryOrderApi.cancelApply(orderId: orderId);
    }catch(e){
      AppToast.alert(e.toString());
    }finally{
      if(mounted)context.loaderOverlay.hide();
    }
    if (mounted) {
      setState(() {
        _dataList.removeAt(index); // 成功后从列表移除
      });
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("已取消申请")));
    }
  }

  // 结算订单
  Future<void> _handleSettleOrder(MysteryOrder order, int index) async {
    if (mounted) {
      // setState(() {
      //   _dataList.removeAt(index); // 成功后从列表移除
      // });
      /*Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>  MysteryAcceptScreen(order: order, partner: order.owner!),
        ),
      );*/
      // ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("结算成功")));

      showPaymentVerifyDialog(
          context: context,
          title: L10n.of(context)!.completeMystery,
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
}