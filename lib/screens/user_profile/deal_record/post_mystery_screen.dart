import 'dart:async';

import 'package:flutter/material.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../config/definition.dart';
import '../../../enums/mystery_deal_status.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../../order/models/mystery_order_request.dart';
import '../../order/mystery_order_screen.dart';
import '../../order/order_screen.dart';
import '../widgets/common_order_card.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/mystery_order_card.dart';
import '../widgets/no_record.dart';

import 'application_selection/application_selection_screen.dart';
import 'mystery_applications_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';
import 'static_records/failed_deal_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;
final Logger _logger = _getIt.get<Logger>();

/// 盲盒记录界面
class PostMysteryScreen extends StatefulWidget {
  final int tabIndex;

  const PostMysteryScreen({super.key, required this.tabIndex});

  @override
  State<PostMysteryScreen> createState() => _PostMysteryRecordsScreenState();
}

class _PostMysteryRecordsScreenState extends State<PostMysteryScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  User user = _getIt.get<User>();

  // 使用 int 作为 key，因为前3个和后2个数据类型不一样
  // 0-1: List<MysteryDeal>, 2-4: List<MysteryOrder>
  final Map<int, List<dynamic>> _dataSources = {
    for (var i = 0; i < 5; i++) i: [],
  };

  // 分页页码
  final Map<int, int> _pages = {
    for (var i = 0; i < 5; i++) i: 1,
  };

  // 刷新控制器
  final Map<int, ptr.RefreshController> _refreshControllers = {
    for (var i = 0; i < 5; i++) i: ptr.RefreshController(initialRefresh: false),
  };

  // 是否正在加载
  final Map<int, bool> _isFetching = {
    for (var i = 0; i < 5; i++) i: false,
  };


  late int _currentPage = widget.tabIndex;
  PaginatedData<List<dynamic>>? _response;
  final GlobalKey formKey = GlobalKey<FormState>();

  final List<bool> _canScroll = List.filled(5, false);

  final List<ScrollController> _scrollControllers =
  List.generate(5, (_) => ScrollController());

  bool _initLoad = true;


  // 获取盲盒的状态ID (前三个Tab)
  MysteryDealStatus _getDealStatusId(int index) {
    switch (index) {
      case 0: return MysteryDealStatus.pending; // 待发布
      case 1: return MysteryDealStatus.post; //   待接单
      // case 2: return MysteryDealStatus.closed; //  已下架
      default: return MysteryDealStatus.pending;
    }
  }

  // 获取订单的状态ID (后两个Tab)
  MysteryOrderStatus _getOrderStatusId(int index) {
    switch (index) {
      case 2:
        return MysteryOrderStatus.pending;//  待执行
      case 3:
        return MysteryOrderStatus.completed; // 已完成
      case 4:
        return MysteryOrderStatus.debatable;  // 有争议
      default:
        return MysteryOrderStatus.pending;
    }
  }


    Future<void> _fetch(int tabIndex) async {
    if (_isFetching[tabIndex]!) return;
    _isFetching[tabIndex] = true;
    PaginatedData<List<dynamic>>? response;
    try {
      if (context.mounted) {
        if (tabIndex < 2) {
          // --- 前两个 Tab：获取盲盒数据 (Deal) ---
          MysteryDealStatus status = _getDealStatusId(tabIndex);
          var res = await MysteryApi.getDealsByStatus(status: status, page: _pages[tabIndex]!);
          if (res != null) {
            response = res;
          }
        } else {
          // --- 后三个 Tab：获取订单数据 (Order) ---
          MysteryOrderStatus statusId = _getOrderStatusId(tabIndex);
          var res = await MysteryOrderApi.getOrdersByStatus(status: statusId, page: _pages[tabIndex]!);
          if (res != null) {
            response = res;
          }
        }
      }
      _response = response;
      if (_response != null) _dataSources[tabIndex]!.addAll(_response!.data);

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
      _dataSources[_currentPage]!.clear();
      _isFetching[_currentPage] = false;
      _pages.update(
        _currentPage,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    await _fetch(_currentPage);
    _refreshControllers[_currentPage]!
        .refreshCompleted(resetFooterState: false);
  }

  /// 如果数据还没有加载就进行加载
  void _loadIfNeeded() async{
    // if(_hasLoaded[_currentPageStatus]!) return;
    if (!_isFetching[_currentPage]! &&
        _dataSources[_currentPage]!.isEmpty) {
      context.loaderOverlay.show();
      await _fetch(_currentPage);
      if(mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await User.checkFailedOrCompleted(context);
      /*for (int i = 0; i < 5; i++) {
        await _fetch(_getStatusFromIndex(i));
      }*/
      // 只加载当前页面
      await _fetch(widget.tabIndex);
      if (mounted) context.loaderOverlay.hide();
    });
    // Expandable Page View controls
    _tabController.addListener(_handleTabChanged);
    _pageController.addListener(_handlePageChanged);
    super.initState();
  }

  @override
  void dispose() {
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
  /// 处理tab变化
  void _handleTabChanged() {
    if (_tabController.index != _currentPage) {
      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
      _loadIfNeeded();
    }
  }
  /// 处理页面变化
  void _handlePageChanged() {
    if (_pageController.page != _currentPage) {
      _tabController.animateTo(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.ease,
      );
      _loadIfNeeded();
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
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
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const DealAppLayout(index: 4),
                ),
                (route) => false,
              );
            },
          ),
          title: Text(
            L10n.of(context)!.postDeal,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Column(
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
                      tabAlignment: TabAlignment.fill,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelPadding: EdgeInsets.zero,
                      onTap: (value) async {
                        setState(() {
                          _currentPage = value;
                          _scrollListener();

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
                StreamProvider<NetworkStatus>(
                  create: (context) =>
                      NetworkStatusService.instance.networkStream,
                  initialData: NetworkStatus.online,
                  child: NetworkAware(
                    action: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) =>
                              PostMysteryScreen(tabIndex: _currentPage),
                        ),
                      );
                    },
                    onlineChild: _initLoad
                        ? Container()
                        : ExpandablePageView(
                            pageSnapping: true,
                            onPageChanged: (value) {
                              // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                              setState(() {
                                _currentPage = value;
                                _scrollListener();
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
                              // 待发布
                              _buildDraft(0),
                              // 待接单
                              _buildApplying(1),
                              // 待完成
                              _buildPending(2),
                              // 待评价
                              _buildCompleted(3),
                              // 回应失败
                              _buildDebatable(4),
                            ],
                          ),
                    offlineChild: ExpandablePageView(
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
                        for (int i = 0; i < 5; i++)
                          ptr.SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: () {
                              _fetch(i);
                            },
                            footer: customFooter(
                              hide: !_canScroll[i],
                            ),
                            controller: _refreshControllers[i]!,
                            child: const NoRecord(),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 待发布tab
  Widget _buildPostItem(BuildContext context, MysteryDeal deal, int index, int status) {
    return Column(
      children: [
        MysteryDealRecord(
          deal: deal,
          showBorder: true,
          buttonsOnPressed: [
            //  删除按钮
                () {
              deleteDealsDialog(
                  context: context,
                  cannelPressed: () {
                    Navigator.of(context).pop();
                  },
                  confirmPressed: () async {
                    await MysteryApi().deleteDeals(id: deal.id).then((value) {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(MaterialPageRoute(
                          builder: (context) =>
                              const PostMysteryScreen(tabIndex: 0)));
                    });
                  });
            },
            //  编辑按钮
            () {
            Navigator.of(context).push(
                MaterialPageRoute(
                builder: (context) => MysteryOrderScreen(order: deal),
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
              }
              // 将order改为发布状态
              try{
                context.loaderOverlay.show();
                await MysteryApi().publishDeal(context, id: deal.id).then((value){
                  setState(() {
                    _dataSources[status]?.removeAt(index);
                  });
                  context.loaderOverlay.hide();
                  if (context.mounted) {
                    Navigator.of(context).pushReplacement(MaterialPageRoute(
                        builder: (context) =>
                        const PostMysteryScreen(tabIndex: 1)));
                  }
                });
              }finally{
                if(context.mounted) context.loaderOverlay.hide();
              }


            }
          ],
          buttonsTexts: [
            L10n.of(context)!.deleteDeal,
            L10n.of(context)!.editDeal,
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
          // TODO 待发布点击事件
          onTap: () {
          },
        )
      ],
    );
  }

  // 待接单tab
  Widget _buildApplyItem(
      BuildContext context,
      GlobalKey<FormState> formKey,
      MysteryDeal deal,
      num originalPrice){
    const applied = false;
    return Column(
      children: [
        MysteryDealRecord(
          deal: deal,
          showBorder: true,
          buttonsTexts: applied
              ? [
            L10n.of(context)!
                .userCloseDeal,
            '',
            L10n.of(context)!
                .application(deal.applicationsCount ),
          ]
              : [
            L10n.of(context)!
                .unpublish,
            L10n.of(context)!
                .editDeal,
            L10n.of(context)!
                .extraFee,
          ],
          buttonsColors: [
            AppColor.paragraph,
            applied
                ? Colors.transparent
                : AppColor
                .paragraph,
            applied
                ? AppColor.secondary
                : AppColor.primary,
          ],
          buttonOutlined: const [
            true,
            false,
            false,
          ],
          buttonsOnPressed: [
            // 取消刊登
                () async {
              if (applied) {
                final controller =
                TextEditingController();
                showCloseDialog(
                    context:
                    context,
                    order: deal,
                    formKey: formKey,
                    controller:
                    controller);
              } else {
                showUnpublishDealDialog(
                    deal: deal,
                    context: context);
              }
            },
                !applied ? () async {
              if (!applied) {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => MysteryOrderScreen(order: deal)));
              } else {
                genericDialog(
                  context: context,
                  title: L10n.of(context)!.cantEdit,
                  msg: L10n.of(context)!.userApplying,
                  buttonText: L10n.of(context)!.checkNow,
                  onDismissed: () async {
                  },
                );
                // TODO 修改盲盒申请页面
                /*Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => ApplicationSelectionScreen(order: deal),
                      ),
                    );*/
              }
            } : null,
            //  任务费加码
                () {
              if (applied) {
                // 查看申请人列表
                //  已有申请人时跳转到选择申请人的列表
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>  MysteryApplicantsScreen(deal: deal),
                  ),
                );
                context.loaderOverlay.hide();
              } else {
                // 任务费加码
                TextEditingController priceController = TextEditingController();
                showPriceUpdateDialog(
                    originalPrice: originalPrice,
                    formKey: formKey,
                    context: context,
                    priceController: priceController,
                    onCancel: () {
                      closeKeyboard();
                      Navigator.of(context).pop();
                    },
                    onConfirm: () async {
                      closeKeyboard();
                      if (!(formKey.currentState as FormState).validate()) {
                        return;
                      }
                      context.loaderOverlay.show();

                      var price = originalPrice;
                      if (priceController.text.isNotEmpty) {
                        price = originalPrice +
                            (double.tryParse(priceController.text) ?? 0.0);
                      }

                      // MAY_CHANGE 金额更新失败的提示文本
                      if (price <= originalPrice) {
                        AppToast.alert('更新失败,金额有误');
                        if (context.mounted) {
                          context.loaderOverlay.hide();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const PostMysteryScreen(tabIndex: 1),
                            ),
                          );
                        }
                        return;
                      }
                      await MysteryApi.priceUpdate(
                          id: deal.id, price: price as double);
                      if (context.mounted) {
                        context.loaderOverlay.hide();
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) =>
                                const PostMysteryScreen(tabIndex: 1),
                          ),
                        );
                      }
                    });
              }
            },
          ],
          //  待接单点击事件
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                  builder: (context) => MysteryApplicantsScreen(deal: deal,)
              )
            );
          },
          enableApplicantCount:
          applied,
        ),
      ],
    );
  }

  // 待完成
  Widget _buildWaitingItem(
      BuildContext context,
      MysteryOrder order,
      int index,
      int status,
      GlobalKey dialogFormKey,
      TextEditingController controller
      ){
    bool isPending = _getOrderStatusId(status) == MysteryOrderStatus.pending;
    return CommonOrderCard(
      order: order,
      onTap: () {
        // TODO 跳转订单详情
        // Navigator.push(context, MaterialPageRoute(builder: (_) => ViewOrderScreen(order: order)));
      },
      actionButtons: [
        // // 按钮1: 联系对方
        // OutlinedButton(
        //   onPressed: () { /* TODO: Chat */ },
        //   style: OutlinedButton.styleFrom(
        //     padding: const EdgeInsets.symmetric(horizontal: 12),
        //     minimumSize: const Size(0, 32),
        //   ),
        //   child: const Text("联系"),
        // ),
        // 按钮2: 确认完成
        ElevatedButton(
          onPressed: () async{
            // TODO: 调用确认完成 API
            context.loaderOverlay.show();
            final newOrder = await MysteryOrderApi.finished(orderId: order.id);
            if(context.mounted) context.loaderOverlay.hide();
            if(newOrder == null){
            }
            else{
              setState((){
                _dataSources[status]?.removeAt(index);
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: isPending ? AppColor.secondary : AppColor.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            minimumSize: const Size(0, 32),
          ),
          child:  Text((isPending ? "确认完成" : "已完成")),
        ),
      ],
    );
  }



  // 待评价 TODO 完成页面所有点击逻辑
  Widget _buildRateItem(
      BuildContext context,
      MysteryOrder order){
    return Column(
      children: [
        CommonOrderCard(
          order: order,
          onTap: () async {

          },
          actionButtons: [],
        ),
      ],
    );
  }
  // 回应/失败 TODO 完成页面所有点击逻辑
  Widget _buildReplyItem(
      BuildContext context,
      MysteryOrder order
      ){
    return Column(
      children: [
        MysteryOrderCard(
          item: order,
          // TODO 回应
          actionButtons: [],
        ),
      ],
    );
  }
  // 草稿(待发布)
  Widget _buildDraft(int status) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9 - 50,
      width: MediaQuery.of(context).size.width,
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () {
          _fetch(status);
        },
        footer: customFooter(
          hide: !_canScroll[0] || _dataSources[status]!.isEmpty,
        ),
        controller: _refreshControllers[status]!,
        child: _isFetching[status]!
            ? Container()
            : _dataSources[status]!.isEmpty
                ? const NoRecord()
                : ListView.builder(
                    controller: _scrollControllers[0],
                    itemCount: _dataSources[status]!.length,
                    itemBuilder: (context, index) {
                      MysteryDeal order = _dataSources[status]![index];
                      return _buildPostItem(context, order, index, status);
                    },
                  ),
      ),
    );
  }
  // 待接单
  Widget _buildApplying(int status){
    return SizedBox(
      height:
      MediaQuery.of(context).size.height * 0.9 -
          50,
      width: MediaQuery.of(context).size.width,
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () {
          _fetch(status);
        },
        footer: customFooter(
          hide: !_canScroll[1] ||
              _dataSources[status]!
                  .isEmpty,
        ),
        controller: _refreshControllers[
        status]!,
        child: _isFetching[status]!
            ? Container()
            : _dataSources[status]!
            .isEmpty
            ? const NoRecord()
            : ListView.builder(
          controller: _scrollControllers[1],
          itemCount: _dataSources[
          status]!
              .length,
          itemBuilder: (context, index) {
            MysteryDeal order = _dataSources[
            status]![index];
            return _buildApplyItem(context, formKey as GlobalKey<FormState>, order, order.price);
          },
        ),
      ),
    );
  }
  // 待完成
  Widget _buildPending(int status){
    return SizedBox(
      height:
      MediaQuery.of(context).size.height * 0.9 -
          50,
      width: MediaQuery.of(context).size.width,
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () {
          _fetch(status);
        },
        footer: customFooter(
          hide: !_canScroll[2] ||
              _dataSources[status]!
                  .isEmpty,
        ),
        controller: _refreshControllers[
        status]!,
        child: _isFetching[status]!
            ? Container()
            : _dataSources[status]!
            .isEmpty
            ? const NoRecord()
            : ListView.builder(
          controller: _scrollControllers[2],
          itemCount: _dataSources[status]!
              .length,
          itemBuilder: (context, index) {
            MysteryOrder order = _dataSources[
            status]![index];
            final GlobalKey dialogFormKey =
            GlobalKey<FormState>();
            final TextEditingController
            controller =
            TextEditingController();

            return _buildWaitingItem(
                context, order, index, status, dialogFormKey, controller);
          },
        ),
      ),
    );
  }
  // 已完成
  Widget _buildCompleted(int status){
    return SizedBox(
    height:
    MediaQuery.of(context).size.height * 0.9 -
        50,
    width: MediaQuery.of(context).size.width,
    child: ptr.SmartRefresher(
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: _refresh,
      onLoading: () {
        _fetch(status);
      },
      footer: customFooter(
        hide: !_canScroll[3] ||
            _dataSources[status]!
                .isEmpty,
      ),
      controller: _refreshControllers[
      status]!,
      child: _isFetching[status]!
          ? Container()
          : _dataSources[status]!.isEmpty
          ? const NoRecord()
          : ListView.builder(
        controller: _scrollControllers[3],
        itemCount: _dataSources[
        status]!
            .length,
        itemBuilder: (context, index) {
          MysteryOrder order = _dataSources[
          status]![index];
          return _buildRateItem(context, order);
        },
      ),
    ),
    );
  }
  // 争议订单
  Widget _buildDebatable(int status){
    return SizedBox(
      height:
      MediaQuery.of(context).size.height * 0.9 -
          50,
      width: MediaQuery.of(context).size.width,
      child: ptr.SmartRefresher(
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: () {
          _fetch(status);
        },
        footer: customFooter(
          hide: !_canScroll[4] ||
              _dataSources[status]!
                  .isEmpty,
        ),
        controller: _refreshControllers[
        status]!,
        child: _isFetching[status]!
            ? Container()
            : _dataSources[status]!
            .isEmpty
            ? const NoRecord()
            : ListView.separated(
          controller: _scrollControllers[4],
          itemCount: _dataSources[
          status]!
              .length,
          padding: const EdgeInsets.all(16),
          separatorBuilder: (c, i) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            MysteryOrder order = _dataSources[
            status]![index];

            return _buildReplyItem(context, order);
          },
        ),
      ),
    );
  }
}
