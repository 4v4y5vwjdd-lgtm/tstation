// import 'package:flutter/cupertino.dart';
// import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
//
// import '../../../enums/mystery_deal_status.dart';
// import '../../../models/mystery_deal.dart';
// import '../../order/apis/mystery_api.dart';
//
// class MysteryListTab extends StatefulWidget {
//   final MysteryDealStatus status; // 盲盒的状态码
//   const MysteryListTab({super.key, required this.status});
//
//   @override
//   State<MysteryListTab> createState() => _MysteryListTabState();
// }
//
// class _MysteryListTabState extends State<MysteryListTab> with AutomaticKeepAliveClientMixin {
//   final RefreshController _refreshController = RefreshController();
//   List<MysteryDeal> _items = []; // 使用盲盒模型
//   int _page = 1;
//
//   @override
//   bool get wantKeepAlive => true; // 关键：保持状态，防止切走后数据丢失
//
//   @override
//   void initState() {
//     super.initState();
//     // 只有当滑到这个 Tab 时，这里才会执行
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _refreshController.requestRefresh();
//     });
//   }
//
//   Future<void> _onRefresh() async {
//     _page = 1;
//     // 请求盲盒 API
//     var res = await MysteryApi.getDealsByStatus(status: widget.status, page: 1);
//     if (mounted && res != null) {
//       setState(() => _items = res.data);
//       _refreshController.refreshCompleted();
//       _refreshController.resetNoData();
//     } else {
//       _refreshController.refreshFailed();
//     }
//   }
//
//   Future<void> _onLoading() async {
//     // ... 上拉加载逻辑，使用 widget.status 和 _page + 1
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     super.build(context);
//     return SmartRefresher(
//       controller: _refreshController,
//       onRefresh: _onRefresh,
//       onLoading: _onLoading,
//       child: ListView.builder(
//         itemCount: _items.length,
//         itemBuilder: (context, index) {
//           // 渲染盲盒卡片
//           return _buildMysteryCard(_items[index]);
//         },
//       ),
//     );
//   }
//
//   Widget _buildMysteryCard(MysteryDeal item) {
//     return ListTile(title: Text("盲盒: ${item.title}"));
//   }
// }