import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/filter_options.dart';
import '../../../models/mystery_order.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../order/apis/mystery_order_api.dart';
import '../mystery_deal_record/mystery_finish_screen.dart';
import '../widgets/no_record.dart';
import '../widgets/universal_order_detail_page.dart';

/// 申请人管理界面(申请中,待执行,执行中,待结算,已完成,有争议)
final _logger = GetIt.instance.get<Logger>();

class ApplicantListTab extends StatefulWidget {
  final int status; // 传入状态用于请求不同接口
  final int mysteryId;
  final Function(int) onCountChanged; // 回调总数
  final FilterOptions filters;
  final VoidCallback? onActionCompleted;

  const ApplicantListTab({
    super.key,
    required this.status,
    required this.mysteryId,
    required this.onCountChanged,
    required this.filters,
    this.onActionCompleted,
  });

  @override
  State<ApplicantListTab> createState() => ApplicantListTabState();
}

// 混入 AutomaticKeepAliveClientMixin 是实现“切换Tab数据不丢失”的关键
class ApplicantListTabState extends State<ApplicantListTab>
    with AutomaticKeepAliveClientMixin {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  List<MysteryOrder> _items = [];
  int _page = 1;
  bool _isInitLoad = false; // 标记是否是第一次加载

  // 必须重写此方法并返回 true
  @override
  bool get wantKeepAlive => true;

  void refreshData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _refreshController.requestRefresh();
      }
    });
  }

  @override
  void didUpdateWidget(covariant ApplicantListTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filters != widget.filters) {
      refreshData();
    }
  }

  @override
  void initState() {
    super.initState();
    // 只有当页面被构建时才触发加载 (懒加载效果)
    // 配合 AutomaticKeepAliveClientMixin，这只会执行一次
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshController.requestRefresh();
    });
  }

  Future<List<MysteryOrder>> _fetchData(int page) async {
    final res = await MysteryOrderApi.getApplicants(
        widget.mysteryId, widget.status, page, widget.filters);
    if (res == null) {
      return [];
    } else {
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
          _isInitLoad = true;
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
    super.build(context);

    return SmartRefresher(
      enablePullDown: true,
      enablePullUp: true,
      controller: _refreshController,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      child: _isInitLoad && _items.isEmpty
          ? NoRecord()
          : ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: _items.length,
              separatorBuilder: (c, i) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = _items[index];
                return UniversalOrderDetailPage(
                  order: item,
                  actionButtons: _buildActionButtons(item, index),
                  isPublisher: true,
                );
              },
            ),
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
            text: L10n.of(context)!.accept,
            color: AppColor.secondary,
            onPressed: ()async{
              showConfirmDialog(context: context, title: '接受盲盒', msg: '确定接受盲盒?', onConfirm: ()async{

                _handleAction(() async {
                  final res = await MysteryOrderApi.acceptById(item.id);
                  widget.onActionCompleted?.call();
                  return res;
                }, index, '接受成功');
              });
            },
            outline: true),
      ];
    }
    // 3. 执行中 (Executing)
    else if (widget.status == MysteryOrderStatus.executing.id) {
      return [
        _buildButton(
            text: '完成任务',
            color: AppColor.primary,
            onPressed: () => _handleAction(
                () =>Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context)=> MysteryFinishScreen(id: item.id))
                ),
                index,
                '任务已完成'),
            outline: true),
      ];
    }

    // 4. 待结算 (Settling) / 已完成 / 有争议
    // 这些状态暂时没有操作按钮，返回空列表
    return [];
  }

  Future<void> _handleAction(
      Future<dynamic> Function() apiCall, int index, String successMsg) async {
    try {
      context.loaderOverlay.show();

      // 执行传入的 API 函数
      final result = await apiCall();

      // 判断成功条件 (根据你的 API 返回类型调整)
      bool isSuccess = false;
      if (result is bool) isSuccess = result;
      if (result != null && result is! bool) isSuccess = true;

      if (isSuccess && mounted) {
        setState(() {
          _items.removeAt(index); // 统一逻辑：状态变了就移出当前列表
        });
        widget.onCountChanged(_items.length); // 更新顶部数量

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(successMsg)));
      } else if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('操作失败')));
      }
    } catch (e) {
      _logger.e(e.toString());
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('发生错误: $e')));
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  // 辅助：快速构建样式统一的实心按钮
  Widget _buildButton(
      {required String text,
      required Color color,
      required VoidCallback onPressed,
      required bool outline}) {
    return OutlinedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5.0),
          ),
        ),
        side: WidgetStateProperty.all(
          BorderSide(
            color: color,
          ),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: outline
            ? null
            : WidgetStateProperty.all(
                color,
              ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 10),
        ),
        minimumSize: WidgetStateProperty.all(
          const Size(60, 30),
        ),
      ),
      child: Text(
        capitalize(text),
        style: TextStyle(
          color: (outline) ? color : Colors.white,
          fontSize: 13,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
