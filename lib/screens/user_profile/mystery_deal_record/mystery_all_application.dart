import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../enums/mystery_deal_status.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/mystery_applications_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import '../widgets/no_record.dart';
import '../widgets/universal_order_detail_page.dart';
import 'mystery_order_detail_screen.dart';

GetIt _getIt = GetIt.instance;
final _logger = _getIt.get<Logger>();
class MysteryAllApplication extends StatefulWidget {
  const MysteryAllApplication({super.key,});

  @override
  State<MysteryAllApplication> createState() => _MysteryAllApplicationState();
}
/// 接盲盒全部记录
class _MysteryAllApplicationState extends State<MysteryAllApplication> {
  final List<MysteryOrder> _orders = [];

  int _page = 1; // API pagination
  bool _isFetching = false; // Scroll fetching loading
  PaginatedData<List<MysteryOrder>>? _response;
  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  User user = _getIt.get<User>();

  Future<void> _fetch() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<MysteryOrder>>? response;
    try {
      if (context.mounted) {
        response = await MysteryOrderApi.getMyAppliedOrders(page: _page);
      }
      _response = response;
      if (_response != null) _orders.addAll(_response!.data);
      setState(() {
        _page++;
        _isFetching = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e) {
      _logger.e(e.toString());
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _isFetching = false;
      _page = 1;
    });
    await _fetch();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetch();
      if (mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: Text(
          L10n.of(context)!.takeMystery,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService.instance.networkStream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              onlineChild: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.9,
                child: ptr.SmartRefresher(
                  enablePullDown: true,
                  enablePullUp: true,
                  onRefresh: _refresh,
                  onLoading: _fetch,
                  controller: _refreshController,
                  footer: customFooter(
                    hide: !canScroll,
                  ),
                  child: _isFetching
                      ? Container()
                      : _orders.isEmpty
                      ? const NoRecord()
                      : ListView.builder(
                    controller: _scrollController,
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      MysteryOrder order = _orders[index];
                      return Column(
                        children: [
                          if (order.orderStatus! != MysteryOrderStatus.cancel.id) // 下架(删除)
                            UniversalOrderDetailPage(order: order, isPublisher: false, actionButtons: const [], statusName:
                              MysteryOrderStatus.fromId(order.orderStatus!).getLocalizedLabel(context),
                            onTap: () async{
                              final deal = await MysteryApi.getDealById(id: order.mysteryId);
                              if(context.mounted){
                                Navigator.of(context).push(
                                    MaterialPageRoute(builder: (context)=>
                                        MysteryOrderDetailScreen(
                                          order: order,
                                          isPublisher: false,
                                          deal: deal,
                                        )));
                              }
                            },)
                        ],
                      );
                    },
                  ),
                ),
              ),
              offlineChild: RefreshIndicator(
                onRefresh: _refresh,
                child: const NoRecord(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
