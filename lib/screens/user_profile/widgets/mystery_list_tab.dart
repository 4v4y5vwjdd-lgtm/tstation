import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../../payment_method_screen.dart';
import '../deal_record/application_selection/mystery_accept_screen.dart';
import '../deal_record/payment_process_detail_screen.dart';
import '../mystery_deal_record/mystery_not_complete_screen.dart';
import 'universal_order_detail_page.dart';

/// 玩盲盒通用tab页面(用于玩盲盒页面)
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
    // 第一次进入页面时，自动触发下拉刷新动画来加载数据
    // 配合 KeepAlive，这只会执行一次
    // WidgetsBinding.instance.addPostFrameCallback((_) {
    //   _refreshController.requestRefresh();
    // });
    // 第一次进入页面时，自动触发下拉刷新动画来加载数据
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // 这里的延时是为了避开 TabBarView 在构建/热重载时的布局计算冲突
      Future.delayed(const Duration(milliseconds: 50), () {
        // 必须判断 mounted，防止页面切换过快导致内存泄漏或报错
        if (mounted) {
          _refreshController.requestRefresh();
        }
      });
    });
  }

  // 模拟 API 请求 (带分页)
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
      _page = 1; // 重置页码
      var newData = await _fetchApi(_page);

      if (mounted) {
        setState(() {
          _dataList = newData; // 覆盖旧数据
        });
        _refreshController.refreshCompleted(); // 结束刷新状态

        // 重置上拉加载的状态（如果之前显示“没有更多”，刷新后需要重置为“还可以加载”）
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
          // return _buildOrderCard(_dataList[index],index);
          return UniversalOrderDetailPage(order: _dataList[index], isPublisher: false, actionButtons: _buildActionButtons(context, _dataList[index], index),);
        },
      ),
    );
  }

  //
  // Widget _buildOrderCard(MysteryOrder item, int index) {
  //   return Container(
  //     padding: const EdgeInsets.all(16),
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(12),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.1),
  //           spreadRadius: 1,
  //           blurRadius: 5,
  //           offset: const Offset(0, 2),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         // 1. 顶部发布者行
  //         _buildHeaderRow(item),
  //         const SizedBox(height: 12),
  //
  //         // 2. 标题
  //         Text(item.mysteryTitle ?? '',
  //             maxLines: 2, overflow: TextOverflow.ellipsis,
  //             style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  //         const SizedBox(height: 12),
  //
  //         // 3. 详情块
  //         _buildDetailBlock(item),
  //         const SizedBox(height: 16),
  //         // 争议部分
  //         if (item.disputeContent != null) ...[
  //           Container(
  //             width: double.infinity,
  //             padding: const EdgeInsets.all(10),
  //             decoration: BoxDecoration(
  //                 color: AppColor.paragraph,
  //                 borderRadius: BorderRadius.circular(8),
  //                 border: Border.all(color: AppColor.paragraph)
  //             ),
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const Text("争议:", style: TextStyle(fontSize: 11, color:Colors.red, fontWeight: FontWeight.bold)),
  //                 const SizedBox(height: 4),
  //                 Text(
  //                   item.disputeContent!,
  //                   style: TextStyle(fontSize: 12, color: AppColor.primary),
  //                 ),
  //               ],
  //             ),
  //           ),
  //           const SizedBox(height: 12),
  //         ],
  //         const Divider(height: 1),
  //         const SizedBox(height: 12),
  //
  //         // 4. 底部：报价与操作按钮
  //         Row(
  //           children: [
  //             Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const Text("我的报价", style: TextStyle(fontSize: 10, color: Colors.grey)),
  //                 Text(
  //                   priceFormat(price: item.price, locale: AppLocalization.currentLocale!, context: context),
  //                   style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
  //                 ),
  //               ],
  //             ),
  //
  //             const Spacer(),
  //
  //
  //
  //             // 动态生成按钮
  //             ..._buildActionButtons(item, index),
  //           ],
  //         )
  //       ],
  //     ),
  //   );
  // }

  // 顶部和详情块
  Widget _buildHeaderRow(MysteryOrder item) {
    return Row(
      children: [
        CircleAvatar(radius: 12, backgroundImage: NetworkImage(item.owner!.avatar)),
        const SizedBox(width: 8),
        Text(item.owner!.username, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const Spacer(),
        Text('发布于 ${timeAgoDisplay(item.updatedAt!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
  Widget _buildDetailBlock(MysteryOrder item) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF7F8FA), borderRadius: BorderRadius.circular(8)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildInfoItem('服务人数', "${item.applicantCount}人"),
          _buildInfoItem("服务时长", item.applicantTime.toString()),
          _buildInfoItem("服务形式", ServiceType.fromId(item.serviceType).label),
        ],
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
          child: const Text("取消申请", style: TextStyle(color: Colors.black54)),
        ),
      ];
    }

    // 2. 待结算 (Settling) -> 结算 + 争议
    else if (widget.status == MysteryOrderStatus.settlement) {
      return [
        // 争议按钮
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            side: const BorderSide(color: Colors.red), // 争议用红色警示
          ),
          child: const Text("争议", style: TextStyle(color: Colors.red)),
        ),
        const SizedBox(width: 8),
        // 结算按钮
        ElevatedButton(
          onPressed: () {
            // TODO: 调用结算 API
            _handleSettleOrder(item, index);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColor.primary, // 结算用绿色表示成功
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text("结算"),
        ),
      ];
    }
    
    else if(widget.status == MysteryOrderStatus.completed){
      return [ElevatedButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
                builder:(context)=> UniversalOrderDetailPage(order: _dataList[0], isPublisher: false,actionButtons: [],)
            )
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green, // 结算用绿色表示成功
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
        child: const Text("结算"),
      )];
    }

    // 其他状态 (待执行、执行中、已完成) -> 暂时无按钮或保持默认
    return [];
  }

  // TODO 取消申请
  Future<void> _handleCancelApply(int orderId, int index) async {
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
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>  MysteryAcceptScreen(order: order, partner: order.owner!),
        ),
      );
      // ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("结算成功")));
    }

  }

  // 显示争议弹窗
  void _showDisputeDialog(int orderId, int index) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('发起争议'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("请填写您的争议理由，客服将介入处理。"),
              const SizedBox(height: 10),
              TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: "请输入争议详情...",
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("取消"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (reasonController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("请输入理由")));
                  return;
                }

                Navigator.pop(context); // 关闭弹窗

                // TODO: 调用提交争议 API
                var res = await MysteryOrderApi.doDispute(orderId: orderId, disputeContent: reasonController.text);
                if(res != null){
                  // 成功
                  if (mounted) {
                    setState(() {
                      _dataList.removeAt(index); // 移至争议列表
                    });
                    ScaffoldMessenger.of(this.context).showSnackBar(const SnackBar(content: Text("争议已提交")));
                  }
                }

              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
              child: const Text("提交"),
            ),
          ],
        );
      },
    );
  }

    Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}