import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../models/mystery_order.dart';
import '../../../utils/package.dart';
import '../../order/apis/mystery_order_api.dart';

/// 玩盲盒通用tab页面
class MysteryListTab extends StatefulWidget {
  final MysteryOrderStatus status;
  const MysteryListTab({super.key, required this.status});

  @override
  State<MysteryListTab> createState() => _MysteryListTabState();
}

class _MysteryListTabState extends State<MysteryListTab> with AutomaticKeepAliveClientMixin {
  // 1. 定义刷新控制器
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshController.requestRefresh();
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
      child: ListView.separated( // 使用 separated 可以方便加间距
        padding: const EdgeInsets.all(12),
        itemCount: _dataList.length,
        separatorBuilder: (c, i) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return _buildOrderCard(_dataList[index]);
        },
      ),
    );
  }

  // UI 构建逻辑 (保持不变，只是为了完整性展示)
  Widget _buildOrderCard(MysteryOrder item) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 发布者行
          Row(
            children: [
              CircleAvatar(radius: 12, backgroundImage: NetworkImage(item.owner!.avatar)),
              const SizedBox(width: 8),
              Text(item.owner!.username, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
              const Spacer(),
              Text('发布于 ${timeAgoDisplay(item.updatedAt!)}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 12),

          // 2. 标题
          Text(item.mysteryTitle??'', maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // 3. 详情块
          Container(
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
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // 4. 底部报价与操作
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("我的报价", style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Text('¥${item.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red)),
                ],
              ),
              const Spacer(),
              if (widget.status == MysteryOrderStatus.applying) // 仅申请中显示取消
                OutlinedButton(
                  onPressed: () {
                    // 这里可以调用 _onRefresh() 来模拟取消成功后的刷新
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("已取消申请")));
                  },
                  style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  child: const Text("取消申请", style: TextStyle(color: Colors.black54)),
                ),
            ],
          )
        ],
      ),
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