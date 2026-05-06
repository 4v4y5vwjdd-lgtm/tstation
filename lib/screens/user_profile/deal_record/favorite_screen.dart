import 'package:flutter/material.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../enums/mystery_deal_status.dart';
import '../../../enums/network_status.dart';
import '../../../enums/verify_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/view_mystery_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/no_record.dart';
import 'post_mystery_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

final _logger = GetIt.instance.get<Logger>();
class _FavoriteScreenState extends State<FavoriteScreen>
    with TickerProviderStateMixin {
  final List<Order> _orders = [];
  final List<Order> _inactiveOrders = [];
  List<dynamic> _ids = [];
  PaginatedData<List<Order>>? _response;
  final ptr.RefreshController _refreshController =
      ptr.RefreshController(initialRefresh: false);
  bool _isFetching = false;
  int _page = 1;
  final User user = GetIt.instance.get<User>();
  bool selectMode = false;
  List<String> selected = [];
  bool selectedAll = false;
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  bool _mysteryInitialized = false;
  bool _orderInitialized = false;
  final List<MysteryDeal> _mysteryOrders = [];
  final List<MysteryDeal> _inactiveMystery = [];
  bool canScrollMystery = true;
  int _pageMystery = 1;
  bool _isFetchingMystery = false;
  PaginatedData<List<MysteryDeal>>? _responseMystery;
  List<dynamic> _idsMystery = [];
  final ScrollController _mysteryScrollController = ScrollController();
  final ptr.RefreshController _mysteryRefreshController =
      ptr.RefreshController(initialRefresh: false);

  late final TabController _tabController;

  Future<void> _refreshMystery() async {
    setState(() {
      _mysteryOrders.clear();
      _inactiveMystery.clear();
      _isFetchingMystery = false;
      _pageMystery = 1;
    });
    await _fetchMystery(true);

    _mysteryRefreshController.refreshCompleted(resetFooterState: true);
  }

  Future<void> _fetchMystery(bool refresh) async {
    if (_isFetchingMystery) return;
    _isFetchingMystery = true;
    if (refresh) {
      _mysteryRefreshController.resetNoData();
      _pageMystery = 1;
    }
    // 2. 获取最新的收藏 ID 列表
    try {
      await MysteryFavoritesApi.fetchFavorites().then((favorites) {
        _idsMystery = favorites.map((e) => e['id']).toList();
      });
    } catch (e) {
      _logger.e(e.toString(), error: e);
      _idsMystery = [];
    }

    if (_idsMystery.isEmpty) {
      setState(() {
        _isFetchingMystery = false;
        _mysteryInitialized = true;
        _mysteryOrders.clear();
      });
      _mysteryRefreshController.refreshCompleted();
      return;
    }
    PaginatedData<List<MysteryDeal>>? response;
    try {
      if (_idsMystery.isEmpty) return;
      if (mounted) {
        response = await MysteryApi.getDealsByIds(
          ids: _idsMystery,
          page: _pageMystery,
        );
      }
      _responseMystery = response;
      if (_responseMystery != null) {
        _mysteryOrders.addAll(_responseMystery!.data);
      }
      setState(() {
        _pageMystery++;
        _isFetchingMystery = false;
        _mysteryInitialized = true;
      });
      for (var order in _mysteryOrders) {
        if (order.statusId != MysteryDealStatus.post.id ||
            (order.verify != VerifyStatus.pending &&
                order.verify != VerifyStatus.verified)) {
          _inactiveMystery.add(order);
        }
      }
      if (_mysteryOrders.isNotEmpty) {
        _mysteryOrders.removeWhere((order) =>
            order.statusId != MysteryDealStatus.post.id ||
            (order.verify != VerifyStatus.pending &&
                order.verify != VerifyStatus.verified));
      }
      if (!_responseMystery!.hasNextPage()) {
        _mysteryRefreshController.loadNoData();
      } else {
        _mysteryRefreshController.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e, s) {
      print(e);
      print(s);
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _fetch(bool refresh) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    if (refresh) {
      await User.fetchFavorites(context).then((favorites) async {
        _ids = favorites.map((e) => e['id']).toList();
      });
    }
    try {
      if (_ids.isEmpty) return;
      if (mounted) {
        response = await Order.getDealById(
          context: context,
          ids: _ids,
          page: _page,
        );
      }
      _response = response;
      if (_response != null) _orders.addAll(_response!.data);
      _page++;
      for (var order in _orders) {
        if (order.statusId != 12 ||
            (order.verify != VerifyStatus.pending &&
                order.verify != VerifyStatus.verified)) {
          _inactiveOrders.add(order);
        }
      }
      if (_orders.isNotEmpty) {
        _orders.removeWhere((order) =>
            order.statusId != 12 ||
            (order.verify != VerifyStatus.pending &&
                order.verify != VerifyStatus.verified));
      }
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
    } catch (e, s) {
      print(e);
      print(s);
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    }finally{
      if (mounted) {
        setState(() {
          _isFetching = false;
          _orderInitialized = true;

        });
      }
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _inactiveOrders.clear();
      _isFetching = false;
      _page = 1;
    });

    await _fetch(true);

    _refreshController.refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(_handleTabSelection);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchMystery(true);
    });
    super.initState();
  }

  void _handleTabSelection() {
    if (_tabController.index == 0) {
      if (!_isFetchingMystery && !_mysteryInitialized) {
        _fetchMystery(true);
      }
    } else if (_tabController.index == 1) {
      if (!_isFetching && _orders.isEmpty) {
        _fetch(true);
      }
    }
    // 切换 Tab 时重置选择模式
    if (!_tabController.indexIsChanging) {
      setState(() {
        selectMode = false;
        selected.clear();
      });
    }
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
  void dispose() {
    _tabController.removeListener(_handleTabSelection);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        if (_inactiveOrders.isNotEmpty) {
          await User.massRemoveFavorites(
            context,
            [for (var order in _inactiveOrders) order.id.toString()],
          );
        }
        if (!context.mounted) return false;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 4),
          ),
          (route) => false,
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () async {
              if (_inactiveOrders.isNotEmpty) {
                await User.massRemoveFavorites(
                  context,
                  [for (var order in _inactiveOrders) order.id.toString()],
                );
              }
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const DealAppLayout(index: 4),
                ),
                (route) => false,
              );
            },
          ),
          title: Text(
            L10n.of(context)!.favoriteScreenTitle,
            style: const TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: StreamProvider<NetworkStatus>(
          create: (context) => NetworkStatusService.instance.networkStream,
          initialData: NetworkStatus.online,
          child: NetworkAware(
            onlineChild: Column(
              children: [
                TabBar(
                  tabAlignment: TabAlignment.fill,
                  indicatorSize: TabBarIndicatorSize.tab,
                  labelPadding: EdgeInsets.zero,
                  indicatorColor: AppColor.secondary,
                  controller: _tabController,
                  labelColor: AppColor.secondary,
                  unselectedLabelColor: AppColor.paragraph,
                  tabs: [
                    //  tab文本
                    Tab(
                      child: Text(
                        L10n.of(context)!.favoriteTabPassive,
                        style: TextStyle(
                          fontSize: 14,

                        ),
                        softWrap: false,
                        overflow: TextOverflow.fade,
                      ),
                    ),
                    Tab(
                      child: Text(
                        L10n.of(context)!.missionList,
                        style: TextStyle(
                          fontSize: 14,
                        ),
                        softWrap: false,
                        overflow: TextOverflow.fade,
                      ),
                    ),
                  ],
                ),
                Expanded(
                    child: TabBarView(controller: _tabController, children: [
                  _buildMysteryFavoriteList(),
                  _buildOrderFavoriteList(),
                ]))
              ],
            ),
            offlineChild: RefreshIndicator(
              onRefresh: _refresh,
              child: const NoRecord(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOrderFavoriteList() {
    return Stack(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.9,
          child: ptr.SmartRefresher(
            enablePullDown: true,
            enablePullUp: true,
            onRefresh: _refresh,
            onLoading: () {
              _fetch(false);
            },
            controller: _refreshController,
            footer: customFooter(
              hide: !canScroll,
            ),
            child: _isFetching && _orders.isEmpty && _inactiveOrders.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : !_orderInitialized ? const Center(child: CircularProgressIndicator()):
            _orders.isEmpty && _inactiveOrders.isEmpty
                    ? NoRecord(
                        customText: L10n.of(context)!.noFavorite,
                      )
                    : ListView(
                        key: const PageStorageKey('order_list'), // 保持滚动位置
                        controller: _scrollController,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _inactiveOrders.isNotEmpty
                                  ? Container(
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: AppColor.paragraph
                                              .withOpacity(0.5),
                                          width: 3,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            color: AppColor.paragraph
                                                .withOpacity(0.5),
                                            padding: const EdgeInsets.all(5),
                                            child: Text(
                                              L10n.of(context)!
                                                  .inactiveFavorites,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ),
                                          for (var order in _inactiveOrders)
                                            Stack(
                                              children: [
                                                GestureDetector(
                                                  onTap: selectMode
                                                      ? () {
                                                          String id = order.id
                                                              .toString();
                                                          setState(() {
                                                            selected.contains(
                                                                    id)
                                                                ? selected
                                                                    .remove(id)
                                                                : selected
                                                                    .add(id);
                                                          });
                                                        }
                                                      : null,
                                                  child: DealRecord(
                                                    order: order,
                                                    showBorder: true,
                                                    inactive: true,
                                                    onLongPress: () {
                                                      _scrollListener();
                                                      setState(() {
                                                        selectMode =
                                                            !selectMode;
                                                        selected.clear();
                                                      });
                                                    },
                                                  ),
                                                ),
                                                if (selectMode)
                                                  Positioned(
                                                    top: 0,
                                                    left: 0,
                                                    child: OutlinedButton(
                                                      onPressed: () {
                                                        String id =
                                                            order.id.toString();
                                                        setState(() {
                                                          selected.contains(id)
                                                              ? selected
                                                                  .remove(id)
                                                              : selected
                                                                  .add(id);
                                                          if (selected.length ==
                                                              _orders.length +
                                                                  _inactiveOrders
                                                                      .length) {
                                                            selectedAll = true;
                                                          } else {
                                                            selectedAll = false;
                                                          }
                                                        });
                                                      },
                                                      style: OutlinedButton
                                                          .styleFrom(
                                                        shape:
                                                            const CircleBorder(),
                                                        side: BorderSide(
                                                          color:
                                                              AppColor.primary,
                                                        ),
                                                        minimumSize:
                                                            const Size(0, 0),
                                                        padding:
                                                            const EdgeInsets
                                                                .all(3),
                                                        backgroundColor: selected
                                                                .contains(order
                                                                    .id
                                                                    .toString())
                                                            ? AppColor.primary
                                                            : Colors.white,
                                                      ),
                                                      child: Icon(
                                                        Icons.check,
                                                        size: 12,
                                                        color: selected
                                                                .contains(order
                                                                    .id
                                                                    .toString())
                                                            ? Colors.white
                                                            : AppColor.primary,
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                        ],
                                      ),
                                    )
                                  : Container(),
                              for (var order in _orders)
                                Stack(
                                  children: [
                                    DealRecord(
                                      onLongPress: () {
                                        _scrollListener();
                                        setState(() {
                                          selectMode = !selectMode;
                                          selected.clear();
                                        });
                                      },
                                      order: order,
                                      showBorder: true,
                                      onTap: () async {
                                        if (user.id == order.owner?.id) {
                                          await pagePresetByStatus(
                                            order: order,
                                            user: user,
                                            context: context,
                                          ).then((page) {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => page,
                                              ),
                                            );
                                          });
                                        } else {
                                          context.loaderOverlay.show();
                                          bool apply = applied(
                                            order.applicantsId,
                                            user.id,
                                          );
                                          bool cancelledDeal = cannotApply(
                                            order.cancelRecord,
                                            order.cancelApplicantsId,
                                            user.id,
                                          );
                                          await Order.viewDeal(
                                            order: order,
                                            context: context,
                                          ).then((deal) {
                                            if (deal != null) {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      ViewOrderScreen(
                                                    enableShare: true,
                                                    order: deal,
                                                    floatingButtonColor:
                                                        apply || cancelledDeal
                                                            ? AppColor.paragraph
                                                                .withOpacity(
                                                                    0.2)
                                                            : AppColor.primary,
                                                    reportable: true,
                                                    floatingButtonText: apply
                                                        ? Text(
                                                            L10n.of(context)!
                                                                .applied,
                                                            style: TextStyle(
                                                              color: AppColor
                                                                  .paragraph
                                                                  .withOpacity(
                                                                      0.5),
                                                              fontSize: 14,
                                                            ),
                                                          )
                                                        : cancelledDeal
                                                            ? Text(
                                                                L10n.of(context)!
                                                                    .cannotApply,
                                                                style:
                                                                    TextStyle(
                                                                  color: AppColor
                                                                      .paragraph
                                                                      .withOpacity(
                                                                          0.5),
                                                                  fontSize: 14,
                                                                ),
                                                              )
                                                            : Text(
                                                                L10n.of(context)!
                                                                    .apply,
                                                                style:
                                                                    const TextStyle(
                                                                  color: Colors
                                                                      .white,
                                                                  fontSize: 14,
                                                                ),
                                                              ),
                                                    floatingButtonAction:
                                                        apply || cancelledDeal
                                                            ? () {}
                                                            : () async {
                                                                await user
                                                                    .updateUserStatus();
                                                                if (!context
                                                                    .mounted)
                                                                  return;
                                                                if (!user
                                                                    .active) {
                                                                  genericDialog(
                                                                    context:
                                                                        context,
                                                                    title: L10n.of(
                                                                            context)!
                                                                        .cannotApply2,
                                                                    msg: L10n.of(
                                                                            context)!
                                                                        .inactiveUser,
                                                                  );
                                                                  return;
                                                                }
                                                                if (!user
                                                                    .isLoggedIn) {
                                                                  Navigator.of(
                                                                          context)
                                                                      .push(
                                                                    MaterialPageRoute(
                                                                      builder:
                                                                          (context) =>
                                                                              const AuthenticationScreen(),
                                                                    ),
                                                                  );
                                                                  return;
                                                                }
                                                                applyConfirmationDialog(
                                                                  context:
                                                                      context,
                                                                  order: order,
                                                                );
                                                              },
                                                    btnDescription: cancelledDeal
                                                        ? '*${L10n.of(context)!.cannotApplyTip}'
                                                        : null,
                                                  ),
                                                ),
                                              );
                                            }
                                            context.loaderOverlay.hide();
                                          });
                                        }
                                      },
                                    ),
                                    if (selectMode)
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            String id = order.id.toString();
                                            setState(() {
                                              selected.contains(id)
                                                  ? selected.remove(id)
                                                  : selected.add(id);
                                              if (selected.length ==
                                                  _orders.length +
                                                      _inactiveOrders.length) {
                                                selectedAll = true;
                                              } else {
                                                selectedAll = false;
                                              }
                                            });
                                          },
                                          style: OutlinedButton.styleFrom(
                                            shape: const CircleBorder(),
                                            side: BorderSide(
                                              color: AppColor.primary,
                                            ),
                                            minimumSize: const Size(0, 0),
                                            padding: const EdgeInsets.all(3),
                                            backgroundColor: selected.contains(
                                                    order.id.toString())
                                                ? AppColor.primary
                                                : Colors.white,
                                          ),
                                          child: Icon(
                                            Icons.check,
                                            size: 12,
                                            color: selected.contains(
                                                    order.id.toString())
                                                ? Colors.white
                                                : AppColor.primary,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              if (selectMode)
                                const SizedBox(
                                  height: 70,
                                ),
                            ],
                          ),
                        ],
                      ),
          ),
        ),
        if (selectMode)
          Positioned(
            bottom: 0,
            child: Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
              decoration: BoxDecoration(
                border: Border.all(
                  width: 0.5,
                  color: AppColor.paragraph.withOpacity(0.6),
                ),
                color: Colors.white,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                      splashFactory: NoSplash.splashFactory,
                    ),
                    onPressed: () {
                      setState(() {
                        selectedAll = !selectedAll;
                        if (selectedAll) {
                          selected.addAll(
                              [for (var order in _orders) order.id.toString()]);
                          selected.addAll([
                            for (var order in _inactiveOrders)
                              order.id.toString()
                          ]);
                        } else {
                          selected.clear();
                        }
                      });
                    },
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  selectedAll ? Colors.white : AppColor.primary,
                            ),
                            color:
                                selectedAll ? AppColor.primary : Colors.white,
                          ),
                          child: Icon(
                            Icons.check,
                            size: 14,
                            color:
                                selectedAll ? Colors.white : AppColor.primary,
                          ),
                        ),
                        const SizedBox(
                          width: 5,
                        ),
                        Text(
                          L10n.of(context)!.selectAll,
                          style: TextStyle(
                            color: AppColor.primary,
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 10),
                    child: SizedBox(
                      width: 220,
                      height: 40,
                      child: FloatingActionButton.extended(
                        // Disable scaling animation
                        heroTag: null,
                        elevation: 0,
                        highlightElevation: 0,
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                        label: Text(
                          L10n.of(context)!.unfavorite,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                        onPressed: () {
                          Dialogs.materialDialog(
                            context: context,
                            title: L10n.of(context)!.unfavorite,
                            msg: L10n.of(context)!.sureToUnfavorite,
                            titleStyle: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                            msgStyle: TextStyle(
                              color: AppColor.paragraph,
                            ),
                            actions: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceAround,
                                children: [
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.32,
                                    height: 35,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        foregroundColor: AppColor.paragraph,
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: Text(
                                        L10n.of(context)!.close,
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                  StatefulBuilder(
                                    builder: (context, setState) {
                                      return SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                                0.32,
                                        height: 35,
                                        child: ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            elevation: 0,
                                            backgroundColor: AppColor.primary,
                                          ),
                                          onPressed: () async {
                                            await User.massRemoveFavorites(
                                              context,
                                              selected,
                                            ).then((value) {
                                              Navigator.of(context).pop();
                                              Navigator.of(context)
                                                  .pushReplacement(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      const FavoriteScreen(),
                                                ),
                                              );
                                            });
                                          },
                                          child: Text(
                                            L10n.of(context)!.confirm,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMysteryFavoriteList() {
    return Stack(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height * 0.9,
          child: ptr.SmartRefresher(
            enablePullDown: true,
            enablePullUp: true,
            onRefresh: _refreshMystery,
            onLoading: () => _fetchMystery(false),
            controller: _mysteryRefreshController,
            footer: customFooter(hide: !canScrollMystery),
            // 正在加载数据且数据为空时以及初始化时显示加载动画
            child: _isFetchingMystery && _mysteryOrders.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : !_mysteryInitialized
                    ? const Center(child: CircularProgressIndicator())
                    : _mysteryOrders.isEmpty
                        ? NoRecord(customText: L10n.of(context)!.noFavorite)
                        : ListView(
                            key: const PageStorageKey('mystery_list'),
                            controller: _mysteryScrollController,
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  for (var deal in _mysteryOrders)
                                    Stack(
                                      children: [
                                        // --- 盲盒列表项 ---
                                        GestureDetector(
                                          onTap: selectMode
                                              ? () => _toggleSelection(
                                                  deal.id.toString())
                                              : () => _navigateToMysteryDetail(
                                                  deal),
                                          child: MysteryDealRecord(
                                            deal: deal,
                                            showBorder: true,
                                            onLongPress: () {
                                              setState(() {
                                                selectMode = !selectMode;
                                                selected.clear();
                                              });
                                            },
                                          ),
                                        ),
                                        // --- 选择勾选框 ---
                                        if (selectMode)
                                          Positioned(
                                            top: 5,
                                            left: 5,
                                            child: _buildSelectionCheck(
                                                deal.id.toString()),
                                          ),
                                      ],
                                    ),
                                  if (selectMode) const SizedBox(height: 80),
                                ],
                              ),
                            ],
                          ),
          ),
        ),
        // --- 底部批量操作栏 ---
        if (selectMode) _buildBottomBatchBar(),
      ],
    );
  }

  void _navigateToMysteryDetail(MysteryDeal deal) {
    if(deal.owner?.id == user.id){
      Navigator.of(context).push(MaterialPageRoute(builder: (_)=>
      PostMysteryScreen(tabIndex: 1)
      ));
    }else{
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ViewMysteryScreen(
            deal: deal,
            initFavorite: true,
          ),
        ),
      );
    }
  }

  // 选中的勾选框样式
  Widget _buildSelectionCheck(String id) {
    bool isSelected = selected.contains(id);
    return OutlinedButton(
      onPressed: () => _toggleSelection(id),
      style: OutlinedButton.styleFrom(
        shape: const CircleBorder(),
        side: BorderSide(color: AppColor.primary),
        minimumSize: const Size(0, 0),
        padding: const EdgeInsets.all(3),
        backgroundColor: isSelected ? AppColor.primary : Colors.white,
      ),
      child: Icon(
        Icons.check,
        size: 12,
        color: isSelected ? Colors.white : AppColor.primary,
      ),
    );
  }

  void _toggleSelection(String id) {
    setState(() {
      if (selected.contains(id)) {
        selected.remove(id);
      } else {
        selected.add(id);
      }
      if (selected.length == _mysteryOrders.length) {
        selectedAll = true;
      } else {
        selectedAll = false;
      }
    });
  }

  Widget _buildBottomBatchBar() {
    return Positioned(
      bottom: 0,
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
        decoration: BoxDecoration(
          border: Border.all(
            width: 0.5,
            color: AppColor.paragraph.withOpacity(0.6),
          ),
          color: Colors.white,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            // --- 左侧：全选按钮 ---
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
                splashFactory: NoSplash.splashFactory,
              ),
              onPressed: () {
                setState(() {
                  selectedAll = !selectedAll;
                  if (selectedAll) {
                    // 将当前 Tab 的所有 ID 加入选中列表
                    selected.addAll(
                        [for (var deal in _mysteryOrders) deal.id.toString()]);
                  } else {
                    selected.clear();
                  }
                });
              },
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selectedAll ? Colors.white : AppColor.primary,
                      ),
                      color: selectedAll ? AppColor.primary : Colors.white,
                    ),
                    child: Icon(
                      Icons.check,
                      size: 14,
                      color: selectedAll ? Colors.white : AppColor.primary,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    L10n.of(context)!.selectAll,
                    style: TextStyle(
                      color: AppColor.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // --- 右侧：取消收藏大按钮 ---
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: SizedBox(
                width: 220,
                height: 40,
                child: FloatingActionButton.extended(
                  elevation: 0,
                  highlightElevation: 0,
                  backgroundColor: AppColor.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)),
                  label: Text(
                    L10n.of(context)!.unfavorite,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  onPressed: () => _showUnfavoriteConfirmDialog(),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showUnfavoriteConfirmDialog() {
    Dialogs.materialDialog(
      context: context,
      title: L10n.of(context)!.unfavorite,
      msg: L10n.of(context)!.sureToUnfavorite,
      titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      msgStyle: TextStyle(color: AppColor.paragraph),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            // 取消按钮
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.32,
              height: 35,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(L10n.of(context)!.close,
                    style: TextStyle(color: AppColor.paragraph, fontSize: 13)),
              ),
            ),
            // 确认按钮
            SizedBox(
              width: MediaQuery.of(context).size.width * 0.32,
              height: 35,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                    elevation: 0, backgroundColor: AppColor.primary),
                onPressed: () async {
                  //  盲盒收藏批量取消
                  await MysteryFavoritesApi.massRemoveFavorites(
                    ids: selected.toList(),
                  ).then((success) {
                    Navigator.of(context).pop();
                    if (success) {
                      _refreshMystery();
                      setState(() {
                        selectMode = false;
                        selected.clear();
                      });
                    }
                  });
                },
                child: Text(L10n.of(context)!.confirm,
                    style: const TextStyle(color: Colors.white, fontSize: 13)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
