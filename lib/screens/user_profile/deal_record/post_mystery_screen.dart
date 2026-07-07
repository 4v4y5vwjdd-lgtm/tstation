import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../config/definition.dart';
import '../../../main.dart' show routeObserver;
import '../../../enums/mystery_deal_status.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../enums/order_type.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/security_guard.dart';
import '../../../utils/toast.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../../widgets/screen/view_mystery_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../../order/models/mystery_order_request.dart';
import '../../order/mystery_order_screen.dart';
import '../mystery_deal_record/mystery_application_selection_screen.dart';
import '../mystery_deal_record/mystery_order_detail_screen.dart';
import '../mystery_deal_record/mystery_pending_cancel_flow.dart';
import '../../jury/jury_dispute_entry.dart';
import '../mystery_deal_record/mystery_review_screen.dart';
import '../mystery_deal_record/waiting_mystery_screen.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/no_record.dart';
import '../widgets/universal_order_detail_page.dart';

GetIt _getIt = GetIt.instance;
final Logger _logger = _getIt.get<Logger>();

/// 盲盒记录界面
class PostMysteryScreen extends StatefulWidget {
  final int tabIndex;
  final bool refreshTargetTabOnOpen;

  const PostMysteryScreen({
    super.key,
    required this.tabIndex,
    this.refreshTargetTabOnOpen = false,
  });

  @override
  State<PostMysteryScreen> createState() => _PostMysteryRecordsScreenState();
}

class _PostMysteryRecordsScreenState extends State<PostMysteryScreen>
    with SingleTickerProviderStateMixin, RouteAware {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  User user = _getIt.get<User>();

  // 0-1: List<MysteryDeal>, 2-4: List<MysteryOrder>
  final Map<int, List<dynamic>> _dataSources = {
    for (var i = 0; i < 5; i++) i: [],
  };

  final Map<int, int> _pages = {
    for (var i = 0; i < 5; i++) i: 1,
  };


  late final Map<int, ptr.RefreshController> _refreshControllers = {
    for (var i = 0; i < 5; i++) i: ptr.RefreshController(initialRefresh: false),
  };


  final Map<int, bool> _isFetching = {
    for (var i = 0; i < 5; i++) i:  false,
  };

  late int _currentPage = widget.tabIndex;
  PaginatedData<List<dynamic>>? _response;
  final GlobalKey formKey = GlobalKey<FormState>();

  final List<bool> _canScroll = List.filled(5, false);

  final List<ScrollController> _scrollControllers =
  List.generate(5, (_) => ScrollController());

  bool _initLoad = true;

  // 获取盲盒的状态ID (前两个Tab)
  MysteryDealStatus _getDealStatusId(int index) {
    switch (index) {
      case 0:
        return MysteryDealStatus.pending; // 待发布
      case 1:
        return MysteryDealStatus.post; //   待接单
      default:
        return MysteryDealStatus.pending;
    }
  }

  // 获取订单的状态ID (后三个Tab)
  MysteryOrderStatus _getOrderStatusId(int index) {
    switch (index) {
      case 2:
        return MysteryOrderStatus.executing; //  待完成
      case 3:
        return MysteryOrderStatus.rate; // 已完成
      case 4:
        return MysteryOrderStatus.debatable; // 有争议
      default:
        return MysteryOrderStatus.executing;
    }
  }

  Future<void> _fetch(int tabIndex, {bool isRefresh = false}) async {
    if (_isFetching[tabIndex]!) return;
    if (mounted) {
      setState(() {
        _isFetching[tabIndex] = true;
      });
    }
    PaginatedData<List<dynamic>>? response;
    try {
      if (context.mounted) {
        if (tabIndex < 2) {
          MysteryDealStatus status = _getDealStatusId(tabIndex);
          var res = await MysteryApi.getDealsByStatus(
              status: status, page: _pages[tabIndex]!);
          if (res != null) {
            response = res;
          }
        } else {
          MysteryOrderStatus statusId = _getOrderStatusId(tabIndex);
          var res = await MysteryOrderApi.getOrdersByStatus(
              status: statusId, page: _pages[tabIndex]!);
          if (res != null) {
            response = res;
          }
        }
      }
      _response = response;
      if (_response != null) {
        if (isRefresh) {
          _dataSources[tabIndex] = _response!.data;
        } else {
          _dataSources[tabIndex]!.addAll(_response!.data);
        }
      }
      if (!mounted) return;
      setState(() {
        _pages.update(
          tabIndex,
              (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching[tabIndex] = false;
        _initLoad = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshControllers[tabIndex]!.loadNoData();
      } else {
        _refreshControllers[tabIndex]!.loadComplete();
      }
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e) {
      _logger.e(e.toString());
      if (mounted) {
        setState(() {
          _isFetching[tabIndex] = false;
        });
        AppToast.warn(L10n.of(context)!.noResult);
      }
    }
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    setState(() {
      _pages.update(
        _currentPage,
            (value) => 1,
        ifAbsent: () => 1,
      );
    });
    await _fetch(_currentPage, isRefresh: true);
    _refreshControllers[_currentPage]!
        .refreshCompleted(resetFooterState: false);
  }

  /// 修改点 1：移除原本不稳定的 SmartRefresher 内部动画触发，改为直接触发静默加载
  void _loadIfNeeded() {
    if (!_isFetching[_currentPage]! && _dataSources[_currentPage]!.isEmpty) {
      _fetch(_currentPage, isRefresh: true);
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController.addListener(_handleTabChanged);
    // 修改点 2：将 PageController 监听器移除，改用 PageView 的 onPageChanged 属性回调，防抖动
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.refreshTargetTabOnOpen) {
        _refresh();
      } else {
        _loadIfNeeded();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void didPopNext() {
    _refreshPendingOrdersTab();
  }

  Future<void> _refreshPendingOrdersTab() async {
    if (!mounted) return;
    const tab = 2;
    setState(() {
      _pages[tab] = 1;
      _dataSources[tab] = [];
    });
    await _fetch(tab, isRefresh: true);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _tabController.removeListener(_handleTabChanged);
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollControllers[_currentPage].hasClients &&
        _scrollControllers[_currentPage].position.maxScrollExtent > 0) {
      _canScroll[_currentPage] = true;
    } else {
      _canScroll[_currentPage] = false;
    }
  }

  /// 处理tab点击
  void _handleTabChanged() {
    if (_tabController.indexIsChanging) {
      setState(() {
        _currentPage = _tabController.index;
      });
      _pageController.jumpToPage(_currentPage);
      _loadIfNeeded();
    }
  }

  /// 处理页面左右滑动
  void _handlePageChanged(int value) {
    if (!_tabController.indexIsChanging) {
      setState(() {
        _currentPage = value;
        _scrollListener();
      });
      _tabController.index = value;
      _loadIfNeeded();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async => true,
      child: Scaffold(
          appBar: AppBar(
            backgroundColor: AppColor.primary,
            elevation: 0.0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              L10n.of(context)!.profileMineCardPassiveOrders,
              style: const TextStyle(fontSize: 18.0, color: Colors.white),
            ),
            centerTitle: true,
          ),
          body: Column(
            children: [
              Container(
                width: MediaQuery.of(context).size.width,
                height: 40,
                alignment: Alignment.center,
                color: Colors.grey.shade100,
                child: Theme(
                  data: ThemeData(
                    textTheme: GoogleFonts.getTextTheme(
                        Global.settings['google_font_family'])
                        .merge(
                      const TextTheme(
                        bodySmall: TextStyle(letterSpacing: -0.3),
                        bodyMedium: TextStyle(letterSpacing: -0.3),
                        bodyLarge: TextStyle(letterSpacing: -0.3),
                      ),
                    ),
                  ),
                  child: TabBar(
                    controller: _tabController,
                    tabAlignment: TabAlignment.fill,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: EdgeInsets.zero,
                    // 修改点 5：移除 onTap 里的多余 setState 与 animateToPage 逻辑，交由 TabController 自身管理
                    indicatorColor: AppColor.secondary,
                    tabs: [
                      Tab(
                        child: Text(
                          L10n.of(context)!.pPost,
                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pApply,
                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pComplete,
                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pRate,
                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pReply,
                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                  child: SafeArea(
                      child: StreamProvider<NetworkStatus>(
                        create: (context) => NetworkStatusService.instance.networkStream,
                        initialData: NetworkStatus.online,
                        child: NetworkAware(
                          onlineChild: PageView(
                            pageSnapping: true,
                            onPageChanged: _handlePageChanged, // 统一抽离回调处理
                            scrollBehavior: DisableScrollGlow(),
                            controller: _pageController,
                            children: [
                              _buildDraft(0),
                              _buildApplying(1),
                              _buildPending(2),
                              _buildCompleted(3),
                              _buildDebatable(4),
                            ],
                          ),
                          offlineChild: Container(),
                        ),
                      ))),
            ],
          )),
    );
  }

  // 待发布tab
  Widget _buildPostItem(
      BuildContext context, MysteryDeal deal, int index, int status) {
    return Column(
      children: [
        MysteryDealRecord(
          deal: deal,
          showBorder: true,
          disableUsername: true,
          buttonsOnPressed: [
            //  删除按钮
                () {
              deleteDealsDialog(
                  title: L10n.of(context)!.deleteItem,
                  msg: L10n.of(context)!.sureDeleteItem,
                  context: context,
                  cannelPressed: () {
                    Navigator.of(context).pop();
                  },
                  confirmPressed: () async {
                    await MysteryApi().deleteDeals(id: deal.id).then((value) {
                      Navigator.of(context).pop();
                      if (mounted) _refresh();
                    });
                  });
            },
            //  编辑按钮
                () {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => MysteryOrderScreen(deal: deal, isMystery: deal.isMystery,),
              ));
            },
            // 发布按钮
                () async {
              await user.updateUserStatus();
              if (!context.mounted) return;
              if (!user.active) {
                genericDialog(
                    context: context,
                    title: L10n.of(context)!.cannotPublish,
                    msg: L10n.of(context)!.inactiveUser);
                return;
              }
              try {
                final body = MysteryOrderRequest(
                  title: deal.title,
                  price: deal.price.toDouble(),
                  maxParticipants: deal.maxParticipants,
                  minServiceDuration: deal.minServiceDuration,
                  images: null,
                  isMystery: deal.isMystery,
                  tags: deal.tags,
                  details: deal.details,
                ).toJson()..removeWhere((k, v) => v == null);
                body['id'] = deal.id;
                context.loaderOverlay.show();
                await MysteryApi.publishDeal(body).then((value) {
                  if (mounted) {
                    setState(() {
                      _dataSources[status]?.removeAt(index);
                    });
                  }
                  context.loaderOverlay.hide();
                  _tabController.animateTo(1); // 自动动画划到下一个 Tab
                });
              } on Exception catch (e) {
                _logger.d(e.toString());
                if (context.mounted) {
                  final msg = e.toString().replaceFirst('Exception: ', '').trim();
                  AppToast.alert(msg.isEmpty ? L10n.of(context)!.postFailed : msg);
                }
              } finally {
                if (context.mounted) context.loaderOverlay.hide();
              }
            }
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
          buttonOutlined: const [true, false, false],
          onTap: () {},
        )
      ],
    );
  }

  // 待接单tab
  Widget _buildApplyItem(BuildContext context, GlobalKey<FormState> formKey,
      MysteryDeal deal, num originalPrice) {
    final bool locked = deal.mysteryOwnerMustCloseNotUnpublish;
    final bool hasApplied = deal.applicationsCount > 0;
    return Column(
      children: [
        MysteryDealRecord(
          deal: deal,
          showBorder: true,
          disableUsername: true,
          buttonsTexts: [
            locked ? L10n.of(context)!.closeItem : L10n.of(context)!.unpublish,
            '',
            hasApplied ? L10n.of(context)!.application(deal.applicationsCount) : '',
          ],
          buttonsColors: [
            AppColor.paragraph,
            Colors.transparent,
            hasApplied ? AppColor.secondary : Colors.transparent,
          ],
          buttonOutlined: const [true, false, false],
          buttonsOnPressed: [
            !locked ? () async {
              showUnpublishDealDialog(deal: deal, context: context);
            } : () async {
              final controller = TextEditingController();
              showCloseDialog(context: context, order: deal, formKey: formKey, controller: controller);
            },
            null,
            hasApplied ? () {
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => MysteryApplicationSelectionScreen(deal: deal)));
            } : null,
          ],
          onTap: () async {
            context.loaderOverlay.show();
            final newDealFuture = MysteryApi.getMysteryDetails(id: deal.id);
            final favoriteFuture = MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
            final favorite = await favoriteFuture;
            final newDeal = await newDealFuture;
            if (context.mounted && newDeal != null) {
              context.loaderOverlay.hide();
              final lockedDetail = newDeal.mysteryOwnerMustCloseNotUnpublish;
              final appsDetail = newDeal.applicationsCount > 0;
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => ViewMysteryScreen(
                    deal: newDeal,
                    initFavorite: favorite,
                    customButtonText: lockedDetail
                        ? L10n.of(context)!.closeItem
                        : (appsDetail
                        ? L10n.of(context)!.application(newDeal.applicationsCount)
                        : L10n.of(context)!.unpublish),
                    customButtonColor: Colors.red,
                    customOnPressed: lockedDetail
                        ? () {
                      final controller = TextEditingController();
                      showCloseDialog(context: context, order: newDeal, formKey: formKey, controller: controller);
                    }
                        : (appsDetail
                        ? () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => MysteryApplicationSelectionScreen(deal: newDeal)));
                    }
                        : () {
                      showUnpublishDealDialog(deal: newDeal, context: context);
                    }),
                  )));
            }
          },
          enableApplicantCount: false,
        ),
      ],
    );
  }

  // 待完成
  Widget _buildWaitingItem(BuildContext context, MysteryOrder order, int index, int status) {
    bool isExecuting = order.orderStatus == MysteryOrderStatus.executing.id;
    bool isPending = order.orderStatus == MysteryOrderStatus.pending.id;
    bool isConfirm = order.orderStatus == MysteryOrderStatus.confirm.id;
    return UniversalOrderDetailPage(
      order: order,
      bottomLeading: isPending && order.isMystery
          ? Row(
        children: [
          CustomDealButton(
            text: L10n.of(context)!.proposeCancelDeal,
            onPressed: () async {
              await runProposeCancelPendingMysteryPaymentFlow(
                context: context,
                orderId: order.id,
                onCancelSuccess: () async {
                  if (!mounted) return;
                  await _refresh();
                },
              );
            },
            color: AppColor.paragraph,
            isOutlined: true,
            fontSize: 13,
            height: 30,
          ),
          const SizedBox(width: 4),
          CustomDealButton(
            text: L10n.of(context)!.contact,
            onPressed: () async => onContact(context, order),
            color: AppColor.primary,
            isOutlined: true,
            fontSize: 13,
            height: 30,
          ),
        ],
      )
          : null,
      priceStatusLabel: isPending
          ? L10n.of(context)!.toBePaidPrepay
          : isConfirm
          ? L10n.of(context)!.waitBuyerConfirm
          : null,
      onTap: () async {
        if (isPending) {
          context.loaderOverlay.show();
          try {
            final res = await Future.wait([
              MysteryOrderApi.getOrderById(orderId: order.id),
              MysteryApi.getDealById(id: order.mysteryId),
              MysteryFavoritesApi.checkFavorites(mysteryId: order.mysteryId),
            ]);
            final newOrder = res[0] as MysteryOrder;
            final deal = res[1] as MysteryDeal;
            final favorite = res[2] as bool;
            if (!context.mounted) return;
            context.loaderOverlay.hide();
            final refreshed = await Navigator.of(context).push<bool>(
              MaterialPageRoute<bool>(
                builder: (context) => MysteryOrderDetailScreen(
                  order: newOrder,
                  deal: deal,
                  isPublisher: true,
                  isFavorite: favorite,
                  actions: [
                    CustomDealButton(
                      text: L10n.of(context)!.contact,
                      onPressed: () async => onContact(context, order),
                      color: AppColor.primary,
                      isOutlined: true,
                      sideColor: AppColor.primary,
                      textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    CustomDealButton(
                      text: L10n.of(context)!.proposeCancelDeal,
                      onPressed: () async => runProposeCancelPendingMysteryPaymentFlow(
                        context: context,
                        orderId: order.id,
                        onCancelSuccess: () async {
                          if (!mounted) return;
                          Navigator.of(context).pop(true);
                        },
                      ),
                      color: AppColor.primary,
                      isOutlined: false,
                    ),
                    Center(child: _pendingPrepayStatusLabel(context)),
                  ],
                ),
              ),
            );
            if (context.mounted && refreshed == true) {
              await _refresh();
            }
          } finally {
            if (context.mounted) context.loaderOverlay.hide();
          }
        } else if (isExecuting || isConfirm) {
          try {
            context.loaderOverlay.show();
            final res = await Future.wait([
              MysteryOrderApi.getOrderById(orderId: order.id),
              MysteryPayment.fetchPaymentDetails(orderId: order.id),
            ]);
            final newOrder = res[0] as MysteryOrder;
            final payment = res[1] as MysteryPayment;
            if (context.mounted) {
              context.loaderOverlay.hide();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => WaitingMysteryScreen(
                        order: newOrder,
                        partner: newOrder.applicant!,
                        isApplicant: false,
                        payment: payment,
                        enableReminder: isConfirm,
                      )));
            }
          } finally {
            if (context.mounted) context.loaderOverlay.hide();
          }
        }
      },
      actionButtons: [
        if (isExecuting || isConfirm)
          CustomDealButton(
            text: L10n.of(context)!.contact,
            onPressed: () async => onContact(context, order),
            color: AppColor.primary,
            isOutlined: false,
          )
        else if (!isPending)
          CustomDealButton(
            text: L10n.of(context)!.remindConfirm,
            onPressed: () async {
              final newOrder = await MysteryOrderApi.getOrderById(orderId: order.id);
              final orderStatus = newOrder.orderStatus != null
                  ? MysteryOrderStatus.fromId(newOrder.orderStatus!)
                  : null;
              if (orderStatus == MysteryOrderStatus.confirm) {
                final res = await MysteryOrderApi.doReminder(orderId: newOrder.id);
                if (!context.mounted) return;
                genericDialog(context: context, title: L10n.of(context)!.reminded, msg: res);
              } else if (orderStatus == MysteryOrderStatus.complete) {
                if (!context.mounted) return;
                genericDialog(
                  context: context,
                  title: L10n.of(context)!.cannotRemind,
                  msg: L10n.of(context)!.dealerConfirmed,
                  buttonText: L10n.of(context)!.goToReview,
                  onDismissed: () async {
                    final payment = await MysteryPayment.fetchPaymentDetails(orderId: newOrder.id);
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => MysteryReviewScreen(
                          order: newOrder,
                          partner: newOrder.applicant!,
                          payment: payment,
                          isOwner: true,
                        ),
                      ),
                    );
                  },
                );
              } else if (orderStatus == MysteryOrderStatus.debatable) {
                final notCompleteFuture = MysteryDebateApi.getDebate(orderId: newOrder.id);
                final dealFuture = MysteryApi.getDealById(id: newOrder.mysteryId);
                final paymentFuture = MysteryPayment.fetchPaymentDetails(orderId: order.id);
                final notComplete = await notCompleteFuture;
                final deal = await dealFuture;
                final payment = await paymentFuture;
                if (!context.mounted || payment == null) return;
                genericDialog(
                  context: context,
                  title: L10n.of(context)!.cannotRemind,
                  msg: L10n.of(context)!.dealerNotComplete,
                  buttonText: L10n.of(context)!.goToReply,
                  onDismissed: () async {
                    final page = await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
                      order: newOrder,
                      partner: newOrder.applicant!,
                      notCompleted: notComplete,
                      isOwner: true,
                      deal: deal,
                      payment: payment,
                    );
                    if (!context.mounted) return;
                    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => page));
                  },
                );
              }
            },
            color: AppColor.primary,
            isOutlined: false,
          ),
      ],
      isPublisher: true,
    );
  }

  Widget _pendingPrepayStatusLabel(BuildContext context) {
    return Text(
      L10n.of(context)!.toBePaidPrepay,
      style: TextStyle(fontSize: 13, color: AppColor.error, fontWeight: FontWeight.w500),
      textAlign: TextAlign.center,
    );
  }

  // 已完成
  Widget _buildRateItem(BuildContext context, MysteryOrder order) {
    return Column(
      children: [
        UniversalOrderDetailPage(
          order: order,
          onTap: () async {
            try {
              context.loaderOverlay.show();
              final payment = await MysteryPayment.fetchPaymentDetails(orderId: order.id);
              if (context.mounted) {
                final reviewed = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                        builder: (_) => MysteryReviewScreen(
                            order: order, partner: order.applicant!, payment: payment, isOwner: true)));
                if (reviewed == true && mounted) {
                  _refresh();
                }
              }
            } finally {
              if (context.mounted) context.loaderOverlay.hide();
            }
          },
          actionButtons: const [],
          isPublisher: true,
        ),
      ],
    );
  }

  // 回应/失败
  Widget _buildReplyItem(BuildContext context, MysteryOrder order) {
    return Column(
      children: [
        UniversalOrderDetailPage(
          order: order,
          actionButtons: const [],
          onTap: () async {
            try {
              context.loaderOverlay.show();
              final notCompleteFuture = MysteryDebateApi.getDebate(orderId: order.id);
              final dealFuture = MysteryApi.getDealById(id: order.mysteryId);
              final paymentFuture = MysteryPayment.fetchPaymentDetails(orderId: order.id);
              final pageFuture = JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
                order: order,
                partner: order.applicant!,
                isOwner: true,
                notCompletedFuture: notCompleteFuture,
                dealFuture: dealFuture,
                paymentFuture: paymentFuture,
              );
              final payment = await paymentFuture;
              if (!context.mounted || payment == null) return;
              final page = await pageFuture;
              if (!context.mounted) return;
              context.loaderOverlay.hide();
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
            } finally {
              if (context.mounted) context.loaderOverlay.hide();
            }
          },
          isPublisher: true,
        ),
      ],
    );
  }

  // 草稿(待发布)
  Widget _buildDraft(int status) {
    final List<dynamic> data = _dataSources[status]!;
    final bool isLoading = _isFetching[status]!;
    return SizedBox.expand(
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () => _fetch(status),
        footer: customFooter(hide: !_canScroll[0] || data.isEmpty),
        controller: _refreshControllers[status]!,
        child: (isLoading && data.isEmpty)
            ? const Center(child: CircularProgressIndicator())
            : data.isEmpty
            ? const NoRecord()
            : ListView.builder(
          controller: _scrollControllers[0],
          itemCount: data.length,
          itemBuilder: (context, index) {
            MysteryDeal order = data[index];
            return _buildPostItem(context, order, index, status);
          },
        ),
      ),
    );
  }

  // 待接单
  Widget _buildApplying(int status) {
    final List<dynamic> data = _dataSources[status]!;
    final bool isLoading = _isFetching[status]!;
    return SizedBox.expand(
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () => _fetch(status),
        footer: customFooter(hide: !_canScroll[1] || data.isEmpty),
        controller: _refreshControllers[status]!,
        child: (isLoading && data.isEmpty)
            ? const Center(child: CircularProgressIndicator())
            : data.isEmpty
            ? const NoRecord()
            : ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          controller: _scrollControllers[1],
          itemCount: data.length,
          itemBuilder: (context, index) {
            MysteryDeal order = data[index];
            return _buildApplyItem(context, formKey as GlobalKey<FormState>, order, order.price);
          },
        ),
      ),
    );
  }

  // 待完成
  Widget _buildPending(int status) {
    final List<dynamic> data = _dataSources[status]!;
    final bool isLoading = _isFetching[status]!;
    return SizedBox.expand(
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () => _fetch(status),
        footer: customFooter(hide: !_canScroll[2] || data.isEmpty),
        controller: _refreshControllers[status]!,
        child: (isLoading && data.isEmpty)
            ? const Center(child: CircularProgressIndicator())
            : data.isEmpty
            ? const NoRecord()
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          controller: _scrollControllers[2],
          itemCount: data.length,
          itemBuilder: (context, index) {
            MysteryOrder order = data[index];
            return _buildWaitingItem(context, order, index, status);
          },
        ),
      ),
    );
  }

  // 待评价
  Widget _buildCompleted(int status) {
    final List<dynamic> data = _dataSources[status]!;
    final bool isLoading = _isFetching[status]!;
    return SizedBox.expand(
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () => _fetch(status),
        footer: customFooter(hide: !_canScroll[3] || data.isEmpty),
        controller: _refreshControllers[status]!,
        child: (isLoading && data.isEmpty)
            ? const Center(child: CircularProgressIndicator())
            : data.isEmpty
            ? const NoRecord()
            : ListView.builder(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          controller: _scrollControllers[3],
          itemCount: data.length,
          itemBuilder: (context, index) {
            MysteryOrder order = data[index];
            return _buildRateItem(context, order);
          },
        ),
      ),
    );
  }

  // 争议订单
  Widget _buildDebatable(int status) {
    final List<dynamic> data = _dataSources[status]!;
    final bool isLoading = _isFetching[status]!;
    return SizedBox.expand(
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () => _fetch(status),
        footer: customFooter(hide: !_canScroll[4] || data.isEmpty),
        controller: _refreshControllers[status]!,
        child: (isLoading && data.isEmpty)
            ? const Center(child: CircularProgressIndicator())
            : data.isEmpty
            ? const NoRecord()
            : ListView.separated(
          controller: _scrollControllers[4],
          itemCount: data.length,
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          separatorBuilder: (c, i) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            MysteryOrder order = data[index];
            return _buildReplyItem(context, order);
          },
        ),
      ),
    );
  }

  Future<void> onContact(BuildContext context, MysteryOrder order) async {
    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: user.id!,
        applicantId: order.applicantId,
        dealId: order.mysteryId,
        type: OrderType.mystery.name);
    if (!context.mounted) return;
    context.loaderOverlay.hide();
    SecurityGuard.push(
        context,
        MaterialPageRoute(
            builder: (_) => OrderChatScreen(
              conversationUuid: conversation?.uuid,
              type: OrderType.mystery,
              dealId: order.mysteryId,
              partner: order.applicant!,
              isOwner: true,
            )));
  }
}