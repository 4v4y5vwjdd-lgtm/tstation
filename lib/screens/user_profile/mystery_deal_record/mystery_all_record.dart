import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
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
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../utils/order_route_helper.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/post_mystery_screen.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/no_record.dart';
import '../widgets/universal_order_detail_page.dart';

GetIt _getIt = GetIt.instance;
final _logger = _getIt.get<Logger>();

/// 合并一条「主帖」或「子订单」用于全部记录列表：主帖整块在前、子单整块在后，块内按时间倒序。
class _PassiveRow {
  _PassiveRow._(this.deal, this.order);

  factory _PassiveRow.deal(MysteryDeal d) => _PassiveRow._(d, null);

  factory _PassiveRow.order(MysteryOrder o) => _PassiveRow._(null, o);

  final MysteryDeal? deal;
  final MysteryOrder? order;

  DateTime get sortTime {
    if (deal != null) return deal!.updateTime;
    final o = order!;
    return o.updatedAt ?? o.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
}

/// 发盲盒全部记录（主帖 + 多状态子订单合并时间线）
class MysteryAllRecord extends StatefulWidget {
  const MysteryAllRecord({super.key});

  @override
  State<MysteryAllRecord> createState() => _MysteryAllRecordState();
}

class _MysteryAllRecordState extends State<MysteryAllRecord> {
  final List<MysteryDeal> _deals = [];
  final List<MysteryOrder> _execOrders = [];
  final List<MysteryOrder> _rateOrders = [];
  final List<MysteryOrder> _debateOrders = [];
  final List<MysteryOrder> _cancelOrders = [];
  final List<MysteryOrder> _failedOrders = [];
  final List<MysteryOrder> _completeOrders = [];
  List<_PassiveRow> _rows = [];

  int _dealPage = 1;
  int _execPage = 1;
  int _ratePage = 1;
  int _debatePage = 1;
  int _cancelPage = 1;
  int _failedPage = 1;
  int _completePage = 1;

  bool _dealHasNext = true;
  bool _execHasNext = true;
  bool _rateHasNext = true;
  bool _debateHasNext = true;
  bool _cancelHasNext = true;
  bool _failedHasNext = true;
  bool _completeHasNext = true;

  bool _isFetching = false;
  bool _initialLoading = true;

  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  void _rebuildRows() {
    final byOrderId = <int, MysteryOrder>{};
    void absorbOrders(List<MysteryOrder> list) {
      for (final o in list) {
        final existing = byOrderId[o.id];
        if (existing == null) {
          byOrderId[o.id] = o;
          continue;
        }
        final tNew = o.updatedAt ?? o.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final tOld = existing.updatedAt ?? existing.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        if (tNew.isAfter(tOld)) byOrderId[o.id] = o;
      }
    }

    absorbOrders(_execOrders);
    absorbOrders(_rateOrders);
    absorbOrders(_debateOrders);
    absorbOrders(_cancelOrders);
    absorbOrders(_failedOrders);
    absorbOrders(_completeOrders);

    final dealRows = _deals.map(_PassiveRow.deal).toList()
      ..sort((a, b) => b.sortTime.compareTo(a.sortTime));
    final orderRows = byOrderId.values.map(_PassiveRow.order).toList()
      ..sort((a, b) => b.sortTime.compareTo(a.sortTime));
    // 先整块主帖（各自按时间），再整块子单（各自按时间）
    _rows = [...dealRows, ...orderRows];
  }

  bool get _anySourceHasNext =>
      _dealHasNext ||
          _execHasNext ||
          _rateHasNext ||
          _debateHasNext ||
          _cancelHasNext ||
          _failedHasNext ||
          _completeHasNext;

  Future<void> _fetch({bool replaceExisting = false}) async {
    if (_isFetching) return;

    if (replaceExisting) {
      _dealPage = 1;
      _execPage = 1;
      _ratePage = 1;
      _debatePage = 1;
      _cancelPage = 1;
      _failedPage = 1;
      _completePage = 1;
      _dealHasNext = true;
      _execHasNext = true;
      _rateHasNext = true;
      _debateHasNext = true;
      _cancelHasNext = true;
      _failedHasNext = true;
      _completeHasNext = true;
      _deals.clear();
      _execOrders.clear();
      _rateOrders.clear();
      _debateOrders.clear();
      _cancelOrders.clear();
      _failedOrders.clear();
      _completeOrders.clear();
    } else if (!_anySourceHasNext) {
      _refreshController.loadNoData();
      return;
    }

    _isFetching = true;
    try {
      if (!context.mounted) return;

      final dealFuture = _dealHasNext
          ? MysteryApi.getMyMysteryDeals(page: _dealPage)
          : Future<PaginatedData<List<MysteryDeal>>?>.value(null);
      final execFuture = _execHasNext
          ? MysteryOrderApi.getOrdersByStatus(status: MysteryOrderStatus.executing, page: _execPage)
          : Future<PaginatedData<List<MysteryOrder>>?>.value(null);
      final rateFuture = _rateHasNext
          ? MysteryOrderApi.getOrdersByStatus(
        status: MysteryOrderStatus.rate,
        page: _ratePage,
        includeReviewed: true,
      )
          : Future<PaginatedData<List<MysteryOrder>>?>.value(null);
      final debateFuture = _debateHasNext
          ? MysteryOrderApi.getOrdersByStatus(status: MysteryOrderStatus.debatable, page: _debatePage)
          : Future<PaginatedData<List<MysteryOrder>>?>.value(null);
      final cancelFuture = _cancelHasNext
          ? MysteryOrderApi.getOrdersByStatus(status: MysteryOrderStatus.cancel, page: _cancelPage)
          : Future<PaginatedData<List<MysteryOrder>>?>.value(null);
      final failedFuture = _failedHasNext
          ? MysteryOrderApi.getOrdersByStatus(status: MysteryOrderStatus.failed, page: _failedPage)
          : Future<PaginatedData<List<MysteryOrder>>?>.value(null);
      final completeFuture = _completeHasNext
          ? MysteryOrderApi.getOrdersByStatus(status: MysteryOrderStatus.complete, page: _completePage)
          : Future<PaginatedData<List<MysteryOrder>>?>.value(null);

      final results = await Future.wait<Object?>([
        dealFuture,
        execFuture,
        rateFuture,
        debateFuture,
        cancelFuture,
        failedFuture,
        completeFuture,
      ]);

      final dealRes = results[0] as PaginatedData<List<MysteryDeal>>?;
      final execRes = results[1] as PaginatedData<List<MysteryOrder>>?;
      final rateRes = results[2] as PaginatedData<List<MysteryOrder>>?;
      final debateRes = results[3] as PaginatedData<List<MysteryOrder>>?;
      final cancelRes = results[4] as PaginatedData<List<MysteryOrder>>?;
      final failedRes = results[5] as PaginatedData<List<MysteryOrder>>?;
      final completeRes = results[6] as PaginatedData<List<MysteryOrder>>?;

      if (dealRes != null) {
        _deals.addAll(dealRes.data);
        _dealHasNext = dealRes.hasNextPage();
        if (_dealHasNext) _dealPage++;
      }
      if (execRes != null) {
        _execOrders.addAll(execRes.data);
        _execHasNext = execRes.hasNextPage();
        if (_execHasNext) _execPage++;
      }
      if (rateRes != null) {
        _rateOrders.addAll(rateRes.data);
        _rateHasNext = rateRes.hasNextPage();
        if (_rateHasNext) _ratePage++;
      }
      if (debateRes != null) {
        _debateOrders.addAll(debateRes.data);
        _debateHasNext = debateRes.hasNextPage();
        if (_debateHasNext) _debatePage++;
      }
      if (cancelRes != null) {
        _cancelOrders.addAll(cancelRes.data);
        _cancelHasNext = cancelRes.hasNextPage();
        if (_cancelHasNext) _cancelPage++;
      }
      if (failedRes != null) {
        _failedOrders.addAll(failedRes.data);
        _failedHasNext = failedRes.hasNextPage();
        if (_failedHasNext) _failedPage++;
      }
      if (completeRes != null) {
        _completeOrders.addAll(completeRes.data);
        _completeHasNext = completeRes.hasNextPage();
        if (_completeHasNext) _completePage++;
      }

      if (!mounted) return;
      setState(() {
        _rebuildRows();
        _isFetching = false;
        _initialLoading = false;
      });

      if (!_anySourceHasNext) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      if (mounted) {
        setState(() {
          _isFetching = false;
          if (replaceExisting) _rebuildRows();
        });
      }
    } catch (e) {
      _logger.e(e.toString());
      if (mounted) {
        setState(() {
          _isFetching = false;
          if (replaceExisting) _rebuildRows();
        });
        AppToast.warn(L10n.of(context)!.noResult);
      }
    }
  }

  Future<void> _refresh() async {
    await _fetch(replaceExisting: true);
    if (mounted) {
      _refreshController.refreshCompleted(resetFooterState: true);
    }
  }

  void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await _fetch();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openMysteryOrder(MysteryOrder order) async {
    await OrderRouteHelper.navigatorByStatus(orderId: order.id);
    if (mounted) await _refresh();
  }

  Widget? getWidgetByStatus(MysteryDeal deal) {
    if (deal.statusId == MysteryDealStatus.post.id) {
      return PostMysteryScreen(tabIndex: 1);
    } else if (deal.statusId == MysteryDealStatus.pending.id) {
      return const PostMysteryScreen(tabIndex: 0);
    } else {
      return null;
    }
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
          L10n.of(context)!.profileMineCardPassiveOrders,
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
            child: Column(
              children: [
                Expanded(
                  child: SafeArea(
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
                        child: _initialLoading && _rows.isEmpty
                            ? const Center(child: CircularProgressIndicator())
                            : _rows.isEmpty
                            ? const NoRecord()
                            : ListView.builder(
                          controller: _scrollController,
                          itemCount: _rows.length,
                          itemBuilder: (context, index) {
                            final row = _rows[index];
                            if (row.deal != null) {
                              final deal = row.deal!;
                              final status = MysteryDealStatus.fromId(deal.statusId!);
                              return Column(
                                children: [
                                  MysteryDealRecord(
                                    deal: deal,
                                    showBorder: true,
                                    displayStatus: deal.statusName ?? status.getLocalizedLabel(context),
                                    onTap: () async {
                                      final page = getWidgetByStatus(deal);
                                      if (context.mounted && page != null) {
                                        await Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => page,
                                          ),
                                        );
                                        if (context.mounted) await _refresh();
                                      }
                                    },
                                  ),
                                ],
                              );
                            }
                            final order = row.order!;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: UniversalOrderDetailPage(
                                order: order,
                                isPublisher: true,
                                onTap: () => _openMysteryOrder(order),
                                actionButtons: const [],
                                statusName:
                                order.applicantAllRecordStatusLabel(context),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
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
