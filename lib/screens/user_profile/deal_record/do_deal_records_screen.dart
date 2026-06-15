// ignore_for_file: prefer__ructors, prefer__literals_to_create_immutables

import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

import '../../../config/definition.dart';
import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../enums/order_type.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/security_guard.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../jury/jury_dispute_entry.dart';
import 'doer_finish_screen.dart';
import 'review_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class DoDealRecordsScreen extends StatefulWidget {
  final int tabIndex;
  final bool refreshTargetTabOnOpen;

  const DoDealRecordsScreen({
    super.key,
    required this.tabIndex,
    this.refreshTargetTabOnOpen = false,
  });

  @override
  State<DoDealRecordsScreen> createState() => _DoDealRecordsScreenState();
}

class _DoDealRecordsScreenState extends State<DoDealRecordsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  final Map<OrderStatus, List<dynamic>> _orders = {
    for (var status in OrderStatus.values) status: [],
  };

  /// Pagination page number
  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.doStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.doStatuses[index.clamp(0, OrderStatus.doStatuses.length - 1)];
  }

  final Map<OrderStatus, ptr.RefreshController> _refreshController = Map.fromEntries(
    OrderStatus.doStatuses.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );

  /// Fetching status for each tab
  final Map<OrderStatus, bool> _isFetching = Map.fromEntries(
    OrderStatus.doStatuses.map((status) => MapEntry(status, false)),
  );

  late int _currentPage = widget.tabIndex;
  User user = _getIt.get<User>();
  PaginatedData<List<Order>>? _response;

  late OrderStatus _currentPageStatus = _getStatusFromIndex(_currentPage);

  final TextEditingController _priceController = TextEditingController();
  final List<bool> _canScroll = List.filled(5, false);
  final List<ScrollController> _scrollController = List.generate(5, (_) => ScrollController());
  Future<void> _fetch(OrderStatus status) async {
    if (_isFetching[status]!) return;
    _isFetching[status] = true;
    PaginatedData<List<Order>>? response;
    try {
      if (context.mounted) {
        response = await User.fetchUserAcceptDealHistory(
          context,
          userId: user.id!,
          acceptStatus: status,
          page: _page[status]!,
        );
      }
      _response = response;
      if (_response != null) _orders[status]!.addAll(_response!.data);
      if(mounted){
        setState(() {
          _page.update(
            status,
                (value) => ++value,
            ifAbsent: () => 1,
          );
          _isFetching[status] = false;
        });
      }
      if (!_response!.hasNextPage()) {
        _refreshController[status]!.loadNoData();
      } else {
        _refreshController[status]!.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e) {
      GetIt.instance.get<Logger>().e(e.toString(), error: e);
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    } finally {}
  }

  Future<void> _refresh() async {
    setState(() {
      _orders[_currentPageStatus]!.clear();
      _isFetching[_currentPageStatus] = false;
      _page.update(
        _currentPageStatus,
            (value) => 1,
        ifAbsent: () => 1,
      );
    });
    await _fetch(_currentPageStatus);
    _refreshController[_currentPageStatus]!.refreshCompleted(resetFooterState: true);
  }

  Future<void> _refetchTabAtIndex(int index) async {
    if (!mounted) return;
    final st = _getStatusFromIndex(index);
    if (!mounted) return;
    setState(() {
      _orders[st]!.clear();
      _isFetching[st] = false;
      _page.update(st, (value) => 1, ifAbsent: () => 1);
    });
    _refreshController[st]!.resetNoData();
    await _fetch(st);
  }

  @override
  void initState() {
    /*WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      // await User.checkFailedOrCompleted(context);
      for (int i = 0; i < 5; i++) {
        await _fetch(_getStatusFromIndex(i));
      }
      if (widget.refreshTargetTabOnOpen) {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        if (mounted) {
          await _refetchTabAtIndex(widget.tabIndex);
        }
      }
      if (mounted) context.loaderOverlay.hide();
    });*/

    // Expandable Page View controls
    _tabController.addListener(() {
      if (_tabController.index != _currentPage) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
    _pageController.addListener(() {
      if (_pageController.page != _currentPage) {
        _tabController.animateTo(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadIfNeeded();
    });
  }
  void _loadIfNeeded() {
    final currentStatus = _getStatusFromIndex(_currentPage);
    if (!_isFetching[currentStatus]! && (_orders[currentStatus]?.isEmpty ?? true)) {
      _refreshController[currentStatus]?.requestRefresh();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController[_currentPage].hasClients && _scrollController[_currentPage].position.maxScrollExtent > 0) {
      _canScroll[_currentPage] = true;
    } else {
      _canScroll[_currentPage] = false;
    }
  }

  void _leave(BuildContext context) {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
      return;
    }
    nav.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const DealAppLayout(index: 4),
      ),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        if (!context.mounted) return false;
        if (Navigator.of(context).canPop()) {
          return true;
        }
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 4),
          ),
              (route) => false,
        );
        return false;
      },
      child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColor.primary,
            elevation: 0.0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => _leave(context),
            ),
            title: Text(
              L10n.of(context)!.profileMineCardActiveOrders,
              style: const TextStyle(fontSize: 18.0, color: Colors.white),
            ),
            centerTitle: true,
          ),
          body:Column(
            children: [
              Container(
                width: MediaQuery.of(context).size.width,
                height: 40,
                alignment: Alignment.center,
                color: Colors.grey.shade100,
                child: Theme(
                  data: ThemeData(
                    textTheme: GoogleFonts.getTextTheme(Global.settings['google_font_family']).merge(
                      const TextTheme(
                        bodySmall: TextStyle(letterSpacing: -0.3),
                        bodyMedium: TextStyle(letterSpacing: -0.3),
                        bodyLarge: TextStyle(letterSpacing: -0.3),
                      ),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: AppColor.secondary,
                    tabAlignment: TabAlignment.fill,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: EdgeInsets.zero,
                    onTap: (value) {
                      setState(() {
                        _currentPage = value;
                        _scrollListener();
                        _currentPageStatus = _getStatusFromIndex(_currentPage);
                        _pageController.animateToPage(
                          _currentPage,
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.ease,
                        );
                      });
                    },
                    tabs: [
                      Tab(
                        child: Text(
                          L10n.of(context)!.applying,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.inProgress,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.confirming,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pRate,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pReply,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: SafeArea(child: StreamProvider<NetworkStatus>(
                create: (context) => NetworkStatusService.instance.networkStream,
                initialData: NetworkStatus.online,
                child: NetworkAware(
                  /*action: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => DoDealRecordsScreen(tabIndex: _currentPage),
                    ),
                  );
                },*/
                  onlineChild: PageView(
                    pageSnapping: true,
                    onPageChanged: (value) {
                      // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                      setState(() {
                        _currentPage = value;
                        _scrollListener();
                        _currentPageStatus = _getStatusFromIndex(_currentPage);
                        _tabController.animateTo(
                          _currentPage,
                          duration: const Duration(
                            milliseconds: 300,
                          ),
                        );
                      });
                      _loadIfNeeded();
                    },
                    scrollBehavior: DisableScrollGlow(),
                    // estimatedPageSize: MediaQuery.of(context).size.height * 0.7,
                    controller: _pageController,
                    children: [
                      SizedBox.expand(
                        child: ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(OrderStatus.doerApplying);
                          },
                          footer: customFooter(
                            hide: !_canScroll[0] || _orders[OrderStatus.doerApplying]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.doerApplying]!,
                          child: _isFetching[OrderStatus.doerApplying]!
                              ? Container()
                              : _orders[OrderStatus.doerApplying]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[0],
                            itemCount: _orders[OrderStatus.doerApplying]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.doerApplying]![index];
                              bool notSelected = applied(order.applicantsId, user.id) &&
                                  order.finalApplicant != null &&
                                  order.finalApplicant!.id != user.id;
                              return DealRecord(
                                order: order,
                                showBorder: true,
                                buttonsOnPressed: [
                                      () {
                                    cancelApplyDialog(
                                      context: context,
                                      order: order,
                                    );
                                  },
                                ],
                                buttonsTexts: [
                                  L10n.of(context)!.cancelApply,
                                ],
                                buttonsColors: [
                                  AppColor.paragraph.withOpacity(0.7),
                                ],
                                buttonOutlined: const [true],
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(builder: (context) {
                                      return ViewOrderScreen(
                                        enableShare: !notSelected,
                                        btnDescription: notSelected ? '*${L10n.of(context)!.notSelectedTip}' : null,
                                        order: _orders[OrderStatus.doerApplying]![index],
                                        floatingButtonText: Text(
                                          L10n.of(context)!.cancelApply,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                        floatingButtonAction: () {
                                          cancelApplyDialog(
                                            context: context,
                                            order: order,
                                          );
                                        },
                                        floatingButtonColor: AppColor.primary,
                                      );
                                    }),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox.expand(

                        child: ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(OrderStatus.doerProcessing);
                          },
                          footer: customFooter(
                            hide: !_canScroll[1] || _orders[OrderStatus.doerProcessing]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.doerProcessing]!,
                          child: _isFetching[OrderStatus.doerProcessing]!
                              ? Container()
                              : _orders[OrderStatus.doerProcessing]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[1],
                            itemCount: _orders[OrderStatus.doerProcessing]!.length,
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              Timer.periodic(const Duration(seconds: 1), (timer) {
                                if (mounted) setState(() {});
                              });
                              Order order = _orders[OrderStatus.doerProcessing]![index];
                              int endTime = (order.startTime!.millisecondsSinceEpoch +
                                  (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);
                              bool canFinish = DateTime.now().millisecondsSinceEpoch >= endTime;
                              Duration timeRemaining = Duration(
                                  milliseconds: DateTime.now().difference(DateTime.fromMillisecondsSinceEpoch(endTime)).inMilliseconds);
                              return DealRecord(
                                order: order,
                                showBorder: true,
                                buttonsOnPressed: [
                                      () async{
                                    context.loaderOverlay.show();
                                    final conversation = await ChatConversation.getChatConversation(
                                        ownerId: order.owner!.id,
                                        applicantId: order.finalApplicant!.id,
                                        dealId: order.id,
                                        type: OrderType.deal.name);
                                    if (context.mounted) {
                                      context.loaderOverlay.hide();
                                      SecurityGuard.push(context, MaterialPageRoute(
                                          builder: (_) => OrderChatScreen(
                                            conversationUuid: conversation?.uuid,
                                            type: OrderType.deal,
                                            dealId:order.id,
                                            partner: order.owner!,
                                            isOwner: false,
                                          )));
                                    }
                                  },
                                ],
                                buttonsTexts: [
                                  L10n.of(context)!.contact
                                  /*canFinish
                                    ? L10n.of(context)!.completeDeal
                                    : durationFormat(
                                  timeRemaining,
                                  TimeFormat.standard,
                                ),*/
                                ],
                                buttonsColors: [
                                  AppColor.primary,
                                ],
                                buttonOutlined: const [
                                  false,
                                ],
                                onTap: () async {
                                  context.loaderOverlay.show();
                                  if (context.mounted) {
                                    context.loaderOverlay.hide();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return WaitingDealScreen(
                                            order: order,
                                            partner: order.owner!,
                                            payment: order.payment,
                                            isOwner: false,
                                          );
                                        },
                                      ),
                                    );
                                  }
                                },
                              );

                            },
                          ),
                        ),
                      ),
                      SizedBox.expand(

                        child: ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(OrderStatus.doerPaying);
                          },
                          footer: customFooter(
                            hide: !_canScroll[2] || _orders[OrderStatus.doerPaying]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.doerPaying]!,
                          child: _isFetching[OrderStatus.doerPaying]!
                              ? Container()
                              : _orders[OrderStatus.doerPaying]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[2],
                            itemCount: _orders[OrderStatus.doerPaying]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.doerPaying]![index];
                              return DealRecord(
                                order: order,
                                showBorder: true,
                                buttonLeadingStatusLabel: L10n.of(context)!.waitBuyerConfirm,
                                buttonsOnPressed: [
                                      () async {
                                    await Order.getDealById(context: context, ids: order.id).then((deal) async {
                                      if ((deal as Order).statusId == 14 && deal.acceptStatusId == 22) {
                                        await Order.finishDealreminder(id: deal.id).then(
                                              (res) => genericDialog(
                                            context: context,
                                            title: L10n.of(context)!.reminded,
                                            msg: res,
                                          ),
                                        );
                                      } else if (deal.acceptStatusId == 32) {
                                        NotCompleted? notCompleted = await Order.fetchNotCompleted(id: deal.id);

                                        if (!context.mounted) return;
                                        genericDialog(
                                          context: context,
                                          title: L10n.of(context)!.cannotRemind,
                                          msg: L10n.of(context)!.dealerNotComplete,
                                          buttonText: L10n.of(context)!.checkNow,
                                          onDismissed: () async {
                                            final page = await JuryDisputeEntry.buildDealReplyOrJuryProgress(
                                              order: deal,
                                              partner: deal.owner!,
                                              payment: deal.payment,
                                              notCompleted: notCompleted!,
                                              isOwner: false,
                                            );
                                            if (!context.mounted) return;
                                            Navigator.of(context).pushReplacement(
                                              MaterialPageRoute(builder: (_) => page),
                                            );
                                          },
                                        );
                                      } else if (deal.statusId == 15) {
                                        if (!context.mounted) return;
                                        genericDialog(
                                          context: context,
                                          title: L10n.of(context)!.cannotRemind,
                                          msg: L10n.of(context)!.dealerConfirmed,
                                          buttonText: L10n.of(context)!.goToReview,
                                          onDismissed: () async {
                                            Navigator.of(context).pushReplacement(
                                              MaterialPageRoute(
                                                builder: (context) => ReviewScreen(
                                                  order: deal,
                                                  partner: deal.owner!,
                                                  payment: deal.payment,
                                                  isOwner: false,
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      }
                                    });
                                  }
                                ],
                                buttonsTexts: [
                                  L10n.of(context)!.remindConfirm,
                                ],
                                buttonsColors: [
                                  AppColor.primary,
                                ],
                                buttonOutlined: const [
                                  false,
                                ],
                                onTap: () async {
                                  context.loaderOverlay.show();
                                  if (context.mounted) {
                                    context.loaderOverlay.hide();
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return WaitingDealScreen(
                                            order: order,
                                            partner: order.owner!,
                                            payment: order.payment,
                                            isOwner: false,
                                            enableReminder: true,
                                          );
                                        },
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox.expand(

                        child: ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(OrderStatus.doerRating);
                          },
                          footer: customFooter(
                            hide: !_canScroll[3] || _orders[OrderStatus.doerRating]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.doerRating]!,
                          child: _isFetching[OrderStatus.doerRating]!
                              ? Container()
                              : _orders[OrderStatus.doerRating]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[3],
                            itemCount: _orders[OrderStatus.doerRating]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.doerRating]![index];
                              return DealRecord(
                                order: order,
                                showBorder: true,
                                onTap: () async {
                                  context.loaderOverlay.show();

                                  if (context.mounted) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) {
                                          return ReviewScreen(
                                            order: order,
                                            partner: order.owner!,
                                            isOwner: false,
                                            payment: order.payment,
                                          );
                                        },
                                      ),
                                    );
                                    context.loaderOverlay.hide();
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),
                      SizedBox.expand(
                        child: ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(OrderStatus.doerReplying);
                          },
                          footer: customFooter(
                            hide: !_canScroll[4] || _orders[OrderStatus.doerReplying]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.doerReplying]!,
                          child: _isFetching[OrderStatus.doerReplying]!
                              ? Container()
                              : _orders[OrderStatus.doerReplying]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[4],
                            itemCount: _orders[OrderStatus.doerReplying]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.doerReplying]![index];
                              return DealRecord(
                                order: order,
                                showBorder: true,
                                onTap: () async {
                                  context.loaderOverlay.show();
                                  final notCompletedFuture =
                                  Order.fetchNotCompleted(id: order.id);
                                  final pageFuture =
                                  JuryDisputeEntry.buildDealReplyOrJuryProgress(
                                    order: order,
                                    partner: order.owner!,
                                    payment: order.payment,
                                    notCompletedFuture: notCompletedFuture,
                                    isOwner: false,
                                  );
                                  final notCompleted = await notCompletedFuture;
                                  if (context.mounted) {
                                    if (notCompleted?.agree ?? false) {
                                      context.loaderOverlay.hide();
                                      genericDialog(
                                        context: context,
                                        title: L10n.of(context)!.acceptCompleteTip,
                                        msg: L10n.of(context)!.changeToPending,
                                        buttonText: L10n.of(context)!.goToReview,
                                        onDismissed: () async {
                                          context.loaderOverlay.show();
                                          await Order.getDealById(
                                            context: context,
                                            ids: order.id,
                                          ).then((deal) {
                                            context.loaderOverlay.hide();
                                            Navigator.of(context)
                                                .push(
                                              MaterialPageRoute(
                                                builder: (context) => ReviewScreen(
                                                  order: deal,
                                                  partner: order.owner!,
                                                  payment: order.payment,
                                                  isOwner: false,
                                                ),
                                              ),
                                            )
                                                .then((value) {
                                              Navigator.of(context).pushReplacement(
                                                MaterialPageRoute(
                                                  builder: (context) => const DoDealRecordsScreen(tabIndex: 4),
                                                ),
                                              );
                                            });
                                          });
                                        },
                                      );
                                      return;
                                    }
                                    final page = await pageFuture;
                                    if (!context.mounted) return;
                                    Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => page),
                                    );
                                    context.loaderOverlay.hide();
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  offlineChild: Container()/*ExpandablePageView(
                  pageSnapping: true,
                  onPageChanged: (value) {
                    // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                    setState(() {
                      _currentPage = value;
                      _tabController.animateTo(
                        _currentPage,
                        duration: const Duration(
                          milliseconds: 300,
                        ),
                      );
                    });
                  },
                  scrollBehavior: DisableScrollGlow(),
                  controller: _pageController,
                  children: [
                    for (var status in OrderStatus.doStatuses)
                      ptr.SmartRefresher(
                        enablePullDown: true,
                        enablePullUp: true,
                        onRefresh: _refresh,
                        onLoading: () {
                          _fetch(status);
                        },
                        footer: customFooter(
                          hide: !_canScroll[OrderStatus.doStatuses.indexOf(status)],
                        ),
                        controller: _refreshController[status]!,
                        child: const NoRecord(),
                      ),
                  ],
                )*/,
                ),
              ),))
            ],
          )
      ),
    );
  }
}
