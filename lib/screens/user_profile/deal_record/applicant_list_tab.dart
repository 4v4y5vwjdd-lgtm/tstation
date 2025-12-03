import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../enums/applicant_type.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../styles/color.dart';
import '../../../utils/package.dart';
import '../../order/apis/mystery_order_api.dart';
import '../widgets/mystery_order_card.dart';


/// 申请人管理界面(申请中,待执行,执行中,待结算,已完成,有争议)
final _logger = GetIt.instance.get<Logger>();
class ApplicantListTab extends StatefulWidget {
  final int status; // 传入状态用于请求不同接口
  final int mysteryId;
  final Function(int) onCountChanged; // 回调总数

  const ApplicantListTab({
    super.key,
    required this.status,
    required this.mysteryId,
    required this.onCountChanged,
  });

  @override
  State<ApplicantListTab> createState() => _ApplicantListTabState();
}

// 混入 AutomaticKeepAliveClientMixin 是实现“切换Tab数据不丢失”的关键
class _ApplicantListTabState extends State<ApplicantListTab> with AutomaticKeepAliveClientMixin {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  List<MysteryOrder> _items = [];
  int _page = 1;
  bool _isInitLoad = true; // 标记是否是第一次加载

  // 必须重写此方法并返回 true
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // 只有当页面被构建时才触发加载 (懒加载效果)
    // 配合 AutomaticKeepAliveClientMixin，这只会执行一次
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshController.requestRefresh();
    });
  }

  // 模拟 API 请求
  Future<List<MysteryOrder>> _fetchData(int page) async {
    final res = await MysteryOrderApi.getApplicants(widget.mysteryId, widget.status, page);
    if(res == null){
      return [];
    }else{
      return res.data;
    }
  }

  void _onRefresh() async {
    try {
      _page = 1;
      var newData = await _fetchData(_page);
      if (mounted) {
        setState(() {
          _items = newData;
        });
        _refreshController.refreshCompleted();
        // 重置上拉加载状态
        _refreshController.resetNoData();

        // 模拟更新总数
        widget.onCountChanged(_items.length);

      }
    } catch (e) {
      _logger.e(e.toString());
      _refreshController.refreshFailed();
    }
  }

  void _onLoading() async {
    try {
      _page++;
      var newData = await _fetchData(_page);
      if (mounted) {
        if (newData.isEmpty) {
          _refreshController.loadNoData();
        } else {
          setState(() {
            _items.addAll(newData);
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
    super.build(context); // 必须调用 super.build

    return SmartRefresher(
      enablePullDown: true,
      enablePullUp: true,
      controller: _refreshController,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _items.length,
        separatorBuilder: (c, i) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final item = _items[index];
          return MysteryOrderCard(
            item: item,
            actionButtons: _buildActionButtons(item, index),
          );
        },
      ),
    );
  }

  // 构建单个申请者卡片
  Widget _buildApplicantCard(MysteryOrder item, int index) {
    bool isApplying = item.orderStatus == MysteryOrderStatus.applying.id;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 头部：头像、姓名、时间
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(item.applicant!.avatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.applicant!.username,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '申请于 ${timeAgoDisplay(item.updatedAt!)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              // 类型标签
              _buildTag(ApplicantType.fromId(item.applicantType).getLocalizedLabel(context), Colors.blue.shade50, Colors.blue),
            ],
          ),

          const Divider(height: 24),

          // 2. 详细信息 Grid
          Row(
            children: [
              Expanded(child: _buildInfoItem("服务人数", "${item.applicantCount}人")),
              Expanded(child: _buildInfoItem("服务时长", item.applicantTime.toString())),
              Expanded(child: _buildInfoItem("服务形式", ServiceType.fromId(item.serviceType).getLocalizedLabel(context))),
            ],
          ),

          const SizedBox(height: 12),

          // 3. 特殊要求 (如果有)
          if (item.applicantRequire != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade100)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("特殊要求:", style: TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.applicantRequire!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 4. 底部：金额与操作按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 金额
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(text: "申请报价: ", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    TextSpan(
                        text: '¥${item.price.toStringAsFixed(2)}',
                        style: const TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),

              // 按钮 (仅申请中显示接受按钮)

                ElevatedButton(
                  onPressed: () async{
                    if(isApplying){
                      await _doAccept(index, item);
                    }else{
                      await _doExecuting(index, item);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.secondary, // 红色按钮
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                  child:  Text(_getBtnString(item)),
                )
            ],
          )
        ],
      ),
    );
  }
  // 根据状态返回按钮的文本.
  String _getBtnString(MysteryOrder order){
    if(order.orderStatus == MysteryOrderStatus.applying.id){
      return '接受';
    }else if(order.orderStatus == MysteryOrderStatus.pending.id){
      return '开始执行';
    }else{
      return '执行中';
    }

  }
  // 接受申请
  Future<bool> _doAccept(int index, MysteryOrder item) async {
    //  申请管理界面接受逻辑
    try{
      context.loaderOverlay.show();
      bool success = await MysteryOrderApi.acceptById(item.id);
      if(success ){
        if(mounted){
          setState(() {
            _items.removeAt(index);
          });
          widget.onCountChanged(_items.length);
          context.loaderOverlay.hide();
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Accept Success')));
        }
        return true;
      }
      return false;
    }finally{
      widget.onCountChanged(_items.length);
      if(mounted) context.loaderOverlay.hide();
    }


  }
  // 开始执行
   Future<MysteryOrder?> _doExecuting(int index, MysteryOrder item) async{
    // 如果状态不是待执行就什么都不做
    if(item.orderStatus != MysteryOrderStatus.pending.id) return null;
    try{
      context.loaderOverlay.show();
      final res = await MysteryOrderApi.doExecuting(orderId: item.id);
      if(res == null){
        if(!mounted)return null;
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('doExecuting Fail')));
        return null;
      }else{
        if(!mounted)return null;
        // 更新order的状态
        setState(() {
          _items.removeAt(index);
        });
        widget.onCountChanged(_items.length);
        context.loaderOverlay.hide();

        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('doExecuting Success')));
        return res;
      }
    }finally{
      widget.onCountChanged(_items.length);
      if(mounted) context.loaderOverlay.hide();
    }

  }

  // 辅助小组件
  Widget _buildTag(String text, Color bg, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10)),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  // 根据 Tab 状态生成对应的按钮
  List<Widget> _buildActionButtons(MysteryOrder item, int index) {
    // 假设 widget.status 是 MysteryOrderStatus 枚举
    // 如果你存的是 int，请先转为枚举或直接判断 int

    // 1. 申请中 (Applying)
    if (widget.status == MysteryOrderStatus.applying.id) {
      return [
        _buildButton(
          text: "接受",
          color: AppColor.secondary,
          onPressed: () => _handleAction(() => MysteryOrderApi.acceptById(item.id), index, "接受成功"),
        ),
      ];
    }

    // 2. 待执行 (Pending)
    else if (widget.status == MysteryOrderStatus.pending.id) {
      return [
        // 取消接受 (灰色/边框按钮)
        OutlinedButton(
          onPressed: (){}/*TODO 取消逻辑() => _handleAction(() => MysteryOrderApi.cancelAccept(item.id), index, "已取消合作")*/,
          style: OutlinedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            side: const BorderSide(color: Colors.grey),
          ),
          child: const Text("取消接受", style: TextStyle(color: Colors.black54)),
        ),
        const SizedBox(width: 8),
        // 开始执行
        _buildButton(
          text: "开始执行",
          color: AppColor.primary, // 假设蓝色
          onPressed: () => _handleAction(() => MysteryOrderApi.doExecuting(orderId: item.id), index, "开始执行"),
        ),
      ];
    }

    // 3. 执行中 (Executing)
    else if (widget.status == MysteryOrderStatus.executing.id) {
      return [
        _buildButton(
          text: "完成任务",
          color: Colors.green,
          onPressed: () => _handleAction(() => MysteryOrderApi.finished(orderId: item.id), index, "任务已完成"),
        ),
      ];
    }

    // 4. 待结算 (Settling) / 已完成 / 有争议
    // 这些状态暂时没有操作按钮，返回空列表
    return [];
  }


  Future<void> _handleAction(Future<dynamic> Function() apiCall, int index, String successMsg) async {
    try {
      context.loaderOverlay.show();

      // 执行传入的 API 函数
      final result = await apiCall();

      // 判断成功条件 (根据你的 API 返回类型调整)
      bool isSuccess = false;
      if (result is bool) isSuccess = result;
      if (result != null && result is! bool) isSuccess = true; // 比如返回了对象

      if (isSuccess && mounted) {
        setState(() {
          _items.removeAt(index); // 统一逻辑：状态变了就移出当前列表
        });
        widget.onCountChanged(_items.length); // 更新顶部数量

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(successMsg)));
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("操作失败")));
      }
    } catch (e) {
      _logger.e(e.toString());
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("发生错误: $e")));
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  // 辅助：快速构建样式统一的实心按钮
  Widget _buildButton({required String text, required Color color, required VoidCallback onPressed}) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        minimumSize: const Size(0, 32), // 控制按钮高度
      ),
      child: Text(text, style: const TextStyle(fontSize: 13)),
    );
  }

}