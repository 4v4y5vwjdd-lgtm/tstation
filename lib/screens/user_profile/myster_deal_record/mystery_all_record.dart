// import 'package:flutter/material.dart';
//
// import 'package:get_it/get_it.dart';
// import 'package:loader_overlay/loader_overlay.dart';
// import 'package:provider/provider.dart';
// import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;
//
// import '../../../enums/network_status.dart';
// import '../../../exceptions/no_internet_exception.dart';
// import '../../../l10n/l10n.dart';
// import '../../../models/mystery_order.dart';
// import '../../../models/order.dart';
// import '../../../models/paginated_data.dart';
// import '../../../models/user.dart';
// import '../../../styles/color.dart';
// import '../../../styles/scroll_behavior.dart';
// import '../../../utils/deal.dart';
// import '../../../utils/network.dart';
// import '../../../utils/package.dart';
// import '../../../utils/toast.dart';
// import '../../../widgets/network_aware.dart';
// import '../widgets/deal_record.dart';
// import '../widgets/no_record.dart';
//
// GetIt _getIt = GetIt.instance;
//
// class MysteryAllRecord extends StatefulWidget {
//   final bool isPost;
//   const MysteryAllRecord({
//     super.key,
//     required this.isPost,
//   });
//
//   @override
//   State<MysteryAllRecord> createState() => _MysteryAllRecordState();
// }
//
// class _MysteryAllRecordState extends State<MysteryAllRecord> {
//   final List<MysteryOrder> _orders = [];
//
//   int _page = 1; // API pagination
//   bool _isFetching = false; // Scroll fetching loading
//   PaginatedData<List<Order>>? _response;
//   final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
//   final ScrollController _scrollController = ScrollController();
//   bool canScroll = true;
//
//   User user = _getIt.get<User>();
//
//   Future<void> _fetch() async {
//     if (_isFetching) return;
//     _isFetching = true;
//     PaginatedData<List<Order>>? response;
//     try {
//       if (context.mounted) {
//         response = widget.isPost
//             ? await User.fetchUserDealHistory(
//           context,
//           userId: user.id!,
//           page: _page,
//         )
//             : await User.fetchUserAcceptDealHistory(
//           context,
//           userId: user.id!,
//           page: _page,
//         );
//       }
//       _response = response;
//       if (_response != null) _orders.addAll(_response!.data);
//       setState(() {
//         _page++;
//         _isFetching = false;
//       });
//       if (!_response!.hasNextPage()) {
//         _refreshController.loadNoData();
//       } else {
//         _refreshController.loadComplete();
//       }
//       // Wait for scroll controller to get the max extent of the page
//       await Future.delayed(const Duration(milliseconds: 50));
//       _scrollListener();
//     } on InternetConnectionException catch (_) {
//       // Handled by NetworkAware widget
//     } catch (e) {
//       if (mounted) AppToast.warn(L10n.of(context)!.noResult);
//     }
//   }
//
//   Future<void> _refresh() async {
//     setState(() {
//       _orders.clear();
//       _isFetching = false;
//       _page = 1;
//     });
//     await _fetch();
//     _refreshController.refreshCompleted(resetFooterState: true);
//   }
//
//   void _scrollListener() {
//     if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
//       canScroll = true;
//     } else {
//       canScroll = false;
//     }
//   }
//
//   @override
//   void initState() {
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       context.loaderOverlay.show();
//       await _fetch();
//       if (mounted) context.loaderOverlay.hide();
//     });
//     super.initState();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: AppColor.primary,
//         elevation: 0.0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
//           onPressed: () {
//             Navigator.of(context).popUntil((route) => route.isFirst);
//           },
//         ),
//         title: Text(
//           widget.isPost ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
//           style: const TextStyle(fontSize: 18.0, color: Colors.white),
//         ),
//         centerTitle: true,
//       ),
//       body: ScrollConfiguration(
//         behavior: DisableScrollGlow(),
//         child: SingleChildScrollView(
//           child: StreamProvider<NetworkStatus>(
//             create: (context) => NetworkStatusService.instance.networkStream,
//             initialData: NetworkStatus.online,
//             child: NetworkAware(
//               onlineChild: SizedBox(
//                 width: MediaQuery.of(context).size.width,
//                 height: MediaQuery.of(context).size.height * 0.9,
//                 child: ptr.SmartRefresher(
//                   enablePullDown: true,
//                   enablePullUp: true,
//                   onRefresh: _refresh,
//                   onLoading: _fetch,
//                   controller: _refreshController,
//                   footer: customFooter(
//                     hide: !canScroll,
//                   ),
//                   child: _isFetching
//                       ? Container()
//                       : _orders.isEmpty
//                       ? const NoRecord()
//                       : ListView.builder(
//                     controller: _scrollController,
//                     itemCount: _orders.length,
//                     itemBuilder: (context, index) {
//                       Order order = _orders[index];
//                       return Column(
//                         children: [
//                           if (order.statusId != 35 && order.acceptStatusId != 36)
//                             DealRecord(
//                               order: order,
//                               showBorder: true,
//                               displayStatus: widget.isPost
//                                   ? order.cancelId != null
//                                   ? L10n.of(context)!.cancelDeal
//                                   : order.statusName
//                                   : order.cancelRecord
//                                   ?.where((e) => e.toString().contains('doer_id: ${user.id}'))
//                                   .firstOrNull !=
//                                   null
//                                   ? L10n.of(context)!.cancelDeal
//                                   : order.acceptStatusId != 20 &&
//                                   order.acceptStatusId != 25 &&
//                                   applied(order.applicantsId, user.id)
//                                   ? L10n.of(context)!.waitingCandidate.replaceAll(RegExp(r'\.'), '')
//                                   : order.acceptStatusName,
//                               onTap: () async {
//                                 Widget page = await pagePresetByStatus(
//                                   context: context,
//                                   order: order,
//                                   user: user,
//                                   cancelId: order.cancelId,
//                                 );
//                                 if (context.mounted) {
//                                   Navigator.of(context).push(
//                                     MaterialPageRoute(
//                                       builder: (context) => page,
//                                     ),
//                                   );
//                                 }
//                               },
//                             ),
//                         ],
//                       );
//                     },
//                   ),
//                 ),
//               ),
//               offlineChild: RefreshIndicator(
//                 onRefresh: _refresh,
//                 child: const NoRecord(),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
