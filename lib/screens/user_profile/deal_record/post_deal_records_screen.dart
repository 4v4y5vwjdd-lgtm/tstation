import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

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
import '../../../utils/dialog.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/security_guard.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../order/order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';
import 'application_selection/application_selection_screen.dart';
import '../../jury/jury_dispute_entry.dart';
import 'review_screen.dart';
import 'static_records/failed_deal_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class PostDealRecordsScreen extends StatefulWidget {
  final int tabIndex;
  /// 为 true 時在首次載入完成後，再強制重拉 [tabIndex] 對應分頁（如申請陪審返回後需最新列表）。
  final bool refreshTargetTabOnOpen;

  const PostDealRecordsScreen({
    super.key,
    required this.tabIndex,
    this.refreshTargetTabOnOpen = false,
  });

  @override
  State<PostDealRecordsScreen> createState() => _PostDealRecordsScreenState();
}

class _PostDealRecordsScreenState extends State<PostDealRecordsScreen> with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  User user = _getIt.get<User>();

  final Map<OrderStatus, List<dynamic>> _orders = {
    for (var status in OrderStatus.values) status: [],
  };

  /// Pagination page number
  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.postStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.postStatuses[index.clamp(0, OrderStatus.postStatuses.length - 1)];
  }

  late final Map<OrderStatus, ptr.RefreshController> _refreshController = Map.fromEntries(
    OrderStatus.postStatuses.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );

  late int _currentPage = widget.tabIndex;
  late OrderStatus _currentPageStatus = _getStatusFromIndex(_currentPage);
  PaginatedData<List<Order>>? _response;
  final GlobalKey formKey = GlobalKey<FormState>();

  final List<bool> _canScroll = List.filled(5, false);

  /// Fetching status for each tab
  final Map<OrderStatus, bool> _isFetching = Map.fromEntries(
    OrderStatus.postStatuses.map((status) => MapEntry(status, false)),
  );
  final List<ScrollController> _scrollController = List.generate(5, (_) => ScrollController());
  bool _initLoad = true;

  Future<void> _fetch(OrderStatus status) async {
    if (_isFetching[status]!) return;
    _isFetching[status] = true;
    PaginatedData<List<Order>>? response;
    try {
      if (context.mounted) {
        response = await User.fetchUserDealHistory(
          context,
          userId: user.id!,
          status: status,
          page: _page[status]!,
        );
      }
      _response = response;
      if (_response != null) _orders[status]!.addAll(_response!.data);
      setState(() {
        _page.update(
          status,
              (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching[status] = false;
        _initLoad = false;
      });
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
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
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
    _refreshController[_currentPageStatus]!.refreshCompleted(resetFooterState: false);
  }

  Future<void> _refetchTabAtIndex(int index) async {
    if (!mounted) return;
    final idx = index.clamp(0, OrderStatus.postStatuses.length - 1);
    final st = _getStatusFromIndex(idx);
    if (!mounted) return;
    setState(() {
      _orders[st]!.clear();
      _isFetching[st] = false;
      _page.update(st, (value) => 1, ifAbsent: () => 1);
    });
    _refreshController[st]!.resetNoData();
    await _fetch(st);
  }

  /// After saving an existing deal in [OrderScreen], we pop with this tab index (0=draft, 1=published).
  Future<void> _refreshAfterOrderEdit(int tabIndex) async {
    if (!mounted) return;
    final idx = tabIndex.clamp(0, OrderStatus.postStatuses.length - 1);
    setState(() {
      _currentPage = idx;
      _currentPageStatus = _getStatusFromIndex(idx);
      for (final status in OrderStatus.postStatuses) {
        _orders[status]!.clear();
        _page[status] = 1;
        _isFetching[status] = false;
      }
    });
    _tabController.index = idx;
    _pageController.jumpToPage(idx);
    for (final status in OrderStatus.postStatuses) {
      _refreshController[status]!.resetNoData();
    }
    context.loaderOverlay.show();
    for (int i = 0; i < OrderStatus.postStatuses.length; i++) {
      if (!mounted) return;
      await _fetch(_getStatusFromIndex(i));
    }
    if (mounted) context.loaderOverlay.hide();
  }

  Future<void> _pushEditOrder(BuildContext context, Order order) async {
    final result = await Navigator.of(context).push<int>(
      MaterialPageRoute(
        builder: (context) => OrderScreen(order: order),
      ),
    );
    if (!mounted || result == null) return;
    await _refreshAfterOrderEdit(result);
  }

  @override
  void initState() {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadIfNeeded();
    });
    super.initState();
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

    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController[_currentPage].hasClients && _scrollController[_currentPage].position.maxScrollExtent > 0) {
      _canScroll[_currentPage] = true;
    } else {
      _canScroll[_currentPage] = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return CustomWillPopScope(
      onWillPop: () async {
        // Navigator.of(context).pushAndRemoveUntil(
        //   MaterialPageRoute(
        //     builder: (context) => const DealAppLayout(index: 4),
        //   ),
        //   (route) => false,
        // );
        //使用 pop() 直接返回上一个路由
        Navigator.of(context).pop();
        return true;
      },
      child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColor.primary,
            elevation: 0.0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () {
                /*Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const DealAppLayout(index: 4),
                ),
                (route) => false,
              );*/
                Navigator.of(context).pop();
              },
            ),
            title: Text(
              L10n.of(context)!.profileMineCardPostedTasks,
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
                    tabAlignment: TabAlignment.fill,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: EdgeInsets.zero,
                    onTap: (value) async {
                      setState(() {
                        _currentPage = value;
                        _scrollListener();
                        _currentPageStatus = _getStatusFromIndex(_currentPage);
                        _pageController.animateToPage(
                          _currentPage,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease,
                        );
                      });
                    },
                    controller: _tabController,
                    indicatorColor: AppColor.secondary,
                    tabs: [
                      Tab(
                        child: Text(
                          L10n.of(context)!.pPost,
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
                          L10n.of(context)!.pApply,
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
                          L10n.of(context)!.pComplete,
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
              Expanded(child: SafeArea(child:  StreamProvider<NetworkStatus>(
                create: (context) => NetworkStatusService.instance.networkStream,
                initialData: NetworkStatus.online,
                child: NetworkAware(
                  /*action: () {
                 Navigator.of(context).pushReplacement(
                   MaterialPageRoute(
                     builder: (context) => PostDealRecordsScreen(tabIndex: _currentPage),
                   ),
                 );
               },*/
                  onlineChild:  PageView(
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
                        _loadIfNeeded();
                      });
                    },
                    scrollBehavior: DisableScrollGlow(),
                    controller: _pageController,
                    children: [
                      SizedBox.expand(
                        child: ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(OrderStatus.dealerPost);
                          },
                          footer: customFooter(
                            hide: !_canScroll[0] || _orders[OrderStatus.dealerPost]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.dealerPost]!,
                          child: _isFetching[OrderStatus.dealerPost]!
                              ? Container()
                              : _orders[OrderStatus.dealerPost]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[0],
                            itemCount: _orders[OrderStatus.dealerPost]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.dealerPost]![index];
                              return Column(
                                children: [
                                  DealRecord(
                                    order: order,
                                    showBorder: true,
                                    buttonsOnPressed: [
                                          () {
                                        deleteDealDialog(
                                          context: context,
                                          order: order,
                                        );
                                      },
                                          () {
                                        _pushEditOrder(context, order);
                                      },
                                          () async {
                                        await user.updateUserStatus();
                                        if (!context.mounted) return;
                                        if (!user.active) {
                                          genericDialog(
                                            context: context,
                                            title: L10n.of(context)!.cannotPublish,
                                            msg: L10n.of(context)!.inactiveUser,
                                          );
                                          return;
                                        }
                                        await Order.publishDeal(
                                          context,
                                          id: order.id,
                                          fromCreate: false,
                                        );
                                        if (context.mounted) {
                                          await _refreshAfterOrderEdit(1);
                                        }
                                      },
                                    ],
                                    buttonsTexts: [
                                      L10n.of(context)!.delete,
                                      L10n.of(context)!.edit2,
                                      L10n.of(context)!.publish,
                                    ],
                                    buttonsColors: [
                                      AppColor.paragraph,
                                      AppColor.paragraph,
                                      AppColor.primary,
                                    ],
                                    buttonOutlined: const [
                                      true,
                                      false,
                                      false,
                                    ],
                                    onTap: () {
                                      Navigator.of(context).push<int?>(
                                        MaterialPageRoute(builder: (context) {
                                          return ViewOrderScreen(
                                            order: order,
                                            deletable: true,
                                            floatingButtonText: Text(
                                              L10n.of(context)!.edit2,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                            floatingButtonColor: AppColor.secondary,
                                            floatingButtonAction: () async {
                                              final r = await Navigator.of(context).push<int>(
                                                MaterialPageRoute(
                                                  builder: (context) => OrderScreen(
                                                    order: order,
                                                  ),
                                                ),
                                              );
                                              if (context.mounted && r != null) {
                                                Navigator.of(context).pop(r);
                                              }
                                            },
                                            secondaryButtonText: Text(
                                              L10n.of(context)!.publish,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                            secondaryButtonColor: AppColor.primary,
                                            secondaryButtonAction: () async {
                                              await user.updateUserStatus();
                                              if (!context.mounted) return;
                                              if (!user.active) {
                                                genericDialog(
                                                  context: context,
                                                  title: L10n.of(context)!.cannotPublish,
                                                  msg: L10n.of(context)!.inactiveUser,
                                                );
                                                return;
                                              }
                                              await Order.publishDeal(
                                                context,
                                                id: order.id,
                                                fromCreate: false,
                                              );
                                              if (context.mounted) {
                                                Navigator.of(context).pop(1);
                                              }
                                            },
                                          );
                                        }),
                                      ).then((r) async {
                                        if (mounted && r != null) {
                                          await _refreshAfterOrderEdit(r);
                                        }
                                      });
                                    },
                                  ),
                                ],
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
                            _fetch(OrderStatus.dealerApply);
                          },
                          footer: customFooter(
                            hide: !_canScroll[1] || _orders[OrderStatus.dealerApply]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.dealerApply]!,
                          child: _isFetching[OrderStatus.dealerApply]!
                              ? Container()
                              : _orders[OrderStatus.dealerApply]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[1],
                            itemCount: _orders[OrderStatus.dealerApply]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.dealerApply]![index];
                              bool applied = (order.applicantsId != null && order.applicantsId!.isNotEmpty) ||
                                  (order.cancelRecord?.isNotEmpty ?? false);
                              return Column(
                                children: [
                                  DealRecord(
                                    order: order,
                                    showBorder: true,
                                    buttonsTexts: applied
                                        ? [
                                      L10n.of(context)!.userCloseDeal,
                                      '',
                                      L10n.of(context)!.application(order.applicantsId?.length ?? 0),
                                    ]
                                        : [
                                      L10n.of(context)!.unpublish,
                                      L10n.of(context)!.edit2,
                                      L10n.of(context)!.extraFee,
                                    ],
                                    buttonsColors: [
                                      AppColor.paragraph,
                                      applied ? Colors.transparent : AppColor.paragraph,
                                      applied ? AppColor.secondary : AppColor.primary,
                                    ],
                                    buttonOutlined: const [
                                      true,
                                      false,
                                      false,
                                    ],
                                    buttonsOnPressed: [
                                          () async {
                                        if (applied) {
                                          final TextEditingController controller = TextEditingController();
                                          closeDealDialog(
                                            context: context,
                                            controller: controller,
                                            formKey: formKey as GlobalKey<FormState>,
                                            order: order,
                                          );
                                        } else {
                                          unpublishDealDialog(
                                            order: order,
                                            context: context,
                                          );
                                        }
                                      },
                                      !applied
                                          ? () async {
                                        await Order.getDealById(context: context, ids: order.id).then((deal) async {
                                          if ((deal as Order).applicantsId != null && deal.applicantsId!.isNotEmpty) {
                                            genericDialog(
                                              context: context,
                                              title: L10n.of(context)!.cantEdit,
                                              msg: L10n.of(context)!.userApplying,
                                              buttonText: L10n.of(context)!.checkNow,
                                              onDismissed: () async {
                                                Navigator.of(context).pushReplacement(
                                                  MaterialPageRoute(
                                                    builder: (context) => ApplicationSelectionScreen(order: deal),
                                                  ),
                                                );
                                              },
                                            );
                                          } else {
                                            await _pushEditOrder(context, deal as Order);
                                          }
                                        });
                                      }
                                          : null,
                                          () {
                                        if (applied) {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => ApplicationSelectionScreen(
                                                order: order,
                                              ),
                                            ),
                                          );
                                        } else {
                                          showPriceUpdateModal(
                                            context: context,
                                            order: order,
                                            originalPrice: order.price,
                                            formKey: formKey as GlobalKey<FormState>,
                                          );
                                        }
                                      },
                                    ],
                                    onTap: () {
                                      Navigator.of(context).push<int?>(
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return ViewOrderScreen(
                                              order: order,
                                              floatingButtonText: applied
                                                  ? null
                                                  : Text(
                                                L10n.of(context)!.edit2,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              floatingButtonColor: applied ? null : AppColor.paragraph,
                                              floatingButtonAction: applied
                                                  ? null
                                                  : () async {
                                                await Order.getDealById(context: context, ids: order.id).then((deal) async {
                                                  if ((deal as Order).applicantsId != null && deal.applicantsId!.isNotEmpty) {
                                                    genericDialog(
                                                      context: context,
                                                      title: L10n.of(context)!.cantEdit,
                                                      msg: L10n.of(context)!.userApplying,
                                                      buttonText: L10n.of(context)!.checkNow,
                                                      onDismissed: () async {
                                                        Navigator.of(context).pushReplacement(
                                                          MaterialPageRoute(
                                                            builder: (context) => ApplicationSelectionScreen(
                                                              order: deal,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  } else {
                                                    final r = await Navigator.of(context).push<int>(
                                                      MaterialPageRoute(
                                                        builder: (context) => OrderScreen(
                                                          order: deal,
                                                        ),
                                                      ),
                                                    );
                                                    if (context.mounted && r != null) {
                                                      Navigator.of(context).pop(r);
                                                    }
                                                  }
                                                });
                                              },
                                              secondaryButtonText: applied
                                                  ? Text(
                                                L10n.of(context)!.application(order.applicantsId?.length ?? 0),
                                                style: const TextStyle(color: Colors.white, fontSize: 14),
                                              )
                                                  : Text(
                                                L10n.of(context)!.extraFee,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 14,
                                                ),
                                              ),
                                              secondaryButtonAction: applied
                                                  ? () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => ApplicationSelectionScreen(
                                                      order: order,
                                                    ),
                                                  ),
                                                );
                                              }
                                                  : () {
                                                // Apply page bottom modal
                                                showPriceUpdateModal(
                                                  context: context,
                                                  order: order,
                                                  originalPrice: order.price,
                                                  formKey: formKey as GlobalKey<FormState>,
                                                );
                                              },
                                              secondaryButtonColor: applied ? AppColor.secondary : AppColor.primary,
                                            );
                                          },
                                        ),
                                      ).then((r) async {
                                        if (mounted && r != null) {
                                          await _refreshAfterOrderEdit(r);
                                        }
                                      });
                                    },
                                    enableApplicantCount: applied,
                                  ),
                                ],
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
                            _fetch(OrderStatus.dealerWaiting);
                          },
                          footer: customFooter(
                            hide: !_canScroll[2] || _orders[OrderStatus.dealerWaiting]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.dealerWaiting]!,
                          child: _isFetching[OrderStatus.dealerWaiting]!
                              ? Container()
                              : _orders[OrderStatus.dealerWaiting]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[2],
                            itemCount: _orders[OrderStatus.dealerWaiting]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.dealerWaiting]![index];
                              final GlobalKey dialogFormKey = GlobalKey<FormState>();
                              final TextEditingController controller = TextEditingController();

                              return DealRecord(
                                order: order,
                                enableReminder: true,
                                showBorder: true,
                                buttonsTexts: [
                                  L10n.of(context)!.contact,
                                ],
                                buttonsOnPressed: [
                                      () async {
                                    context.loaderOverlay.show();
                                    final conversation = await ChatConversation.getChatConversation(
                                        ownerId: order.owner!.id,
                                        applicantId: order.finalApplicant!.id,
                                        dealId:order.id,
                                        type: OrderType.deal.name);
                                    if (context.mounted) {
                                      context.loaderOverlay.hide();
                                      SecurityGuard.push(context, MaterialPageRoute(
                                          builder: (_) => OrderChatScreen(
                                            conversationUuid: conversation?.uuid,
                                            type: OrderType.deal,
                                            dealId: order.id,
                                            partner: order.finalApplicant!,
                                            isOwner: true,
                                          )));
                                    }
                                  },
                                ],
                                buttonsColors: [
                                  AppColor.primary,
                                ],
                                buttonOutlined: const [
                                  false,
                                ],
                                onTap: () async {
                                  if (!context.mounted) return;
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) {
                                        return WaitingDealScreen(
                                          order: order,
                                          payment: order.payment,
                                          partner: order.finalApplicant!,
                                          isOwner: true,
                                        );
                                      },
                                    ),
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
                            _fetch(OrderStatus.dealerRate);
                          },
                          footer: customFooter(
                            hide: !_canScroll[3] || _orders[OrderStatus.dealerRate]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.dealerRate]!,
                          child: _isFetching[OrderStatus.dealerRate]!
                              ? Container()
                              : _orders[OrderStatus.dealerRate]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[3],
                            itemCount: _orders[OrderStatus.dealerRate]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.dealerRate]![index];
                              return Column(
                                children: [
                                  DealRecord(
                                    order: order,
                                    showBorder: true,
                                    onTap: () async {
                                      context.loaderOverlay.show();
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) {
                                            return ReviewScreen(
                                              order: order,
                                              partner: order.finalApplicant!,
                                              payment: order.payment,
                                              isOwner: true,
                                            );
                                          },
                                        ),
                                      );
                                      context.loaderOverlay.hide();
                                    },
                                  ),
                                ],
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
                            _fetch(OrderStatus.dealerReply);
                          },
                          footer: customFooter(
                            hide: !_canScroll[4] || _orders[OrderStatus.dealerReply]!.isEmpty,
                          ),
                          controller: _refreshController[OrderStatus.dealerReply]!,
                          child: _isFetching[OrderStatus.dealerReply]!
                              ? Container()
                              : _orders[OrderStatus.dealerReply]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                            controller: _scrollController[4],
                            itemCount: _orders[OrderStatus.dealerReply]!.length,
                            itemBuilder: (context, index) {
                              Order order = _orders[OrderStatus.dealerReply]![index];
                              return Column(
                                children: [
                                  DealRecord(
                                    order: _orders[OrderStatus.dealerReply]![index],
                                    showBorder: true,
                                    onTap: () async {
                                      context.loaderOverlay.show();
                                      final notCompletedFuture =
                                      Order.fetchNotCompleted(id: order.id);
                                      final pageFuture =
                                      JuryDisputeEntry.buildDealReplyOrJuryProgress(
                                        order: order,
                                        partner: order.finalApplicant!,
                                        payment: order.payment,
                                        notCompletedFuture: notCompletedFuture,
                                        isOwner: true,
                                      );
                                      final notCompleted = await notCompletedFuture;
                                      if (!context.mounted) return;
                                      if (notCompleted?.agree ?? false) {
                                        context.loaderOverlay.hide();
                                        genericDialog(
                                          context: context,
                                          title: L10n.of(context)!.acceptNotCompleted,
                                          msg: L10n.of(context)!.changedToFailed,
                                          buttonText: L10n.of(context)!.checkNow,
                                          onDismissed: () {
                                            Navigator.of(context)
                                                .push(
                                              MaterialPageRoute(
                                                builder: (context) => FailedDealScreen(
                                                  isOwner: true,
                                                  order: order,
                                                  payment: order.payment,
                                                  notCompleted: notCompleted!,
                                                ),
                                              ),
                                            )
                                                .then((value) {
                                              Navigator.of(context).pushReplacement(
                                                MaterialPageRoute(
                                                  builder: (context) => const PostDealRecordsScreen(tabIndex: 4),
                                                ),
                                              );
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
                                    },
                                  ),
                                ],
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
                   for (var status in OrderStatus.postStatuses)
                     ptr.SmartRefresher(
                       enablePullDown: true,
                       enablePullUp: true,
                       onRefresh: _refresh,
                       onLoading: () {
                         _fetch(status);
                       },
                       footer: customFooter(
                         hide: !_canScroll[OrderStatus.postStatuses.indexOf(status)],
                       ),
                       controller: _refreshController[status]!,
                       child: const NoRecord(),
                     ),
                 ],
               )*/,
                ),
              ))),
            ],
          )
      ),
    );
  }

  @override
  bool get wantKeepAlive => true;
}
