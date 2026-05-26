
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../utils/order_route_helper.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/composes/dialog/membership_fee_dialog.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/network_aware.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/do_mystery_screen.dart';
import '../widgets/no_record.dart';
import '../widgets/universal_order_detail_page.dart';
import 'mystery_order_detail_screen.dart';
import 'mystery_payment_screen.dart';

GetIt _getIt = GetIt.instance;
final _logger = _getIt.get<Logger>();

class MysteryAllApplication extends StatefulWidget {
  const MysteryAllApplication({super.key});

  @override
  State<MysteryAllApplication> createState() => _MysteryAllApplicationState();
}

/// 接盲盒全部记录
class _MysteryAllApplicationState extends State<MysteryAllApplication> {
  final List<MysteryOrder> _orders = [];

  int _page = 1; // API pagination
  bool _isFetching = false; // Scroll fetching loading
  PaginatedData<List<MysteryOrder>>? _response;
  final ptr.RefreshController _refreshController =
  ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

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
    if (_scrollController.hasClients &&
        _scrollController.position.maxScrollExtent > 0) {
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

  /// [OrderRouteHelper] 对「待支付」申请者会进「接」主页；本列表要求进详情操作付款，故保留独立分支。
  Future<void> _navigateApplyingOrPendingDetail(MysteryOrder fresh) async {
    final status = MysteryOrderStatus.fromId(fresh.orderStatus!);
    List<Widget>? actions;
    if (status == MysteryOrderStatus.applying) {
      actions = [
        CustomDealButton(
          text: L10n.of(context)!.cancelApply,
          onPressed: () async {
            try {
              context.loaderOverlay.show();
              await MysteryOrderApi.cancelApply(orderId: fresh.id);
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => const DoMysteryScreen(tabIndex: 0),
                  ),
                );
              }
            } catch (e) {
              GetIt.instance.get<Logger>().e(e.toString(), error: e);
            } finally {
              if (context.mounted) context.loaderOverlay.hide();
            }
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(L10n.of(context)!.cancelApply)),
              );
            }
          },
          color: AppColor.primary,
          isOutlined: false,
          fontSize: 15,
          height: 50,
        ),
      ];
    } else if (status == MysteryOrderStatus.pending) {
      actions = [
        CustomDealButton(
          text: L10n.of(context)!.mysteryBuyerGoToStart,
          onPressed: () async{
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MysteryPaymentScreen(
                  order: fresh,
                  partner: fresh.owner!,
                ),
              ),
            );
          },
          color: AppColor.primary,
          isOutlined: false,
          fontSize: 15,
          height: 50,
        ),
      ];
    }

    try {
      context.loaderOverlay.show();
      final dealFuture = MysteryApi.getDealById(id: fresh.mysteryId);
      final favoriteFuture =
      MysteryFavoritesApi.checkFavorites(mysteryId: fresh.mysteryId);
      final favorite = await favoriteFuture;
      final deal = await dealFuture;
      if (!mounted) return;
      context.loaderOverlay.hide();
      final refreshed = await Navigator.of(context).push<bool>(
        MaterialPageRoute<bool>(
          builder: (context) => MysteryOrderDetailScreen(
            order: fresh,
            isPublisher: false,
            isFavorite: favorite,
            deal: deal,
            actions: actions,
          ),
        ),
      );
      if (mounted && refreshed == true) {
        await _refresh();
      }
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  Future<void> _onOrderTap(MysteryOrder order) async {
    final listStatus = MysteryOrderStatus.fromId(order.orderStatus ?? 0);
    if (listStatus == MysteryOrderStatus.applying ||
        listStatus == MysteryOrderStatus.pending) {
      final fresh = await MysteryOrderApi.getOrderById(orderId: order.id);
      if (!mounted) return;
      final status = MysteryOrderStatus.fromId(fresh.orderStatus!);
      if (status == MysteryOrderStatus.applying ||
          status == MysteryOrderStatus.pending) {
        await _navigateApplyingOrPendingDetail(fresh);
        return;
      }
    }

    await OrderRouteHelper.navigatorByStatus(orderId: order.id);
    if (mounted) await _refresh();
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
          L10n.of(context)!.profileMineCardInvitedExperts,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: StreamProvider<NetworkStatus>(
        create: (context) => NetworkStatusService.instance.networkStream,
        initialData: NetworkStatus.online,
        child: NetworkAware(
          onlineChild: ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SizedBox.expand(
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  itemCount: _orders.length,
                  itemBuilder: (context, index) {
                    final order = _orders[index];
                    return Column(
                      children: [
                        UniversalOrderDetailPage(
                          order: order,
                          isPublisher: false,
                          actionButtons: const [],
                          statusName: order
                              .applicantAllRecordStatusLabel(context),
                          onTap: () => _onOrderTap(order),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          offlineChild: RefreshIndicator(
            onRefresh: _refresh,
            child: const NoRecord(),
          ),
        ),
      ),
    );
  }
}
