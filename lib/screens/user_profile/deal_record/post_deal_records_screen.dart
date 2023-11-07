import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/network.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../../order/order_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

import 'all_record_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class PostDealRecordsScreen extends StatefulWidget {
  final int tabIndex;
  const PostDealRecordsScreen({super.key, required this.tabIndex});

  @override
  State<PostDealRecordsScreen> createState() => _PostDealRecordsScreenState();
}

class _PostDealRecordsScreenState extends State<PostDealRecordsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  User user = _getIt.get<User>();

  final Map<OrderStatus, List<dynamic>> _deals = {
    for (var status in OrderStatus.values) status: [],
  };

  final Map<OrderStatus, bool> _hasMore = Map.fromEntries(
    OrderStatus.postStatuses.map((status) => MapEntry(status, true)),
  );

  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.postStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.postStatuses[index.clamp(0, OrderStatus.postStatuses.length - 1)];
  }

  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  List<ScrollController> _scrollController = [];

  late int _currentPage = widget.tabIndex;
  late OrderStatus currentPageStatus = _getStatusFromIndex(_currentPage);

  final GlobalKey formKey = GlobalKey<FormState>();

  Future<void> _fetchHistory(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      PaginatedData<List<Order>>? record = await User.fetchUserDealHistory(
        userId: user.id!,
        status: status,
        page: _page[status]!,
      );
      if (record!.data.isNotEmpty) {
        setState(() {
          if (!record.hasNextPage()) {
            _hasMore[status] = false;
          }
          _deals[status]!.addAll([...record.data]);
          _isFetching = false;
          _page.update(
            status,
            (value) => ++value,
            ifAbsent: () => 1,
          );
        });
      } else {
        setState(() {
          _isFetching = false;
          _hasMore[status] = false;
        });
      }
    } catch (e) {
      AppToast.warn('無法取得記錄');
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _isFetching = false;
      _hasMore[currentPageStatus] = true;
      _page.update(
        currentPageStatus,
        (value) => 1,
        ifAbsent: () => 1,
      );
      _deals[currentPageStatus] = [];
    });
    context.loaderOverlay.show();
    await _fetchHistory(currentPageStatus);
    _isLoading = false;
    if (context.mounted) context.loaderOverlay.hide();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 5; i++) {
        await _fetchHistory(_getStatusFromIndex(i));
      }
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
    });

    _scrollController = List.generate(5, (index) => ScrollController());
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

    for (var controller in _scrollController) {
      // Controller for fetching on scroll
      controller.addListener(() async {
        if (controller.position.extentAfter < 300) {
          await _fetchHistory(currentPageStatus);
        }
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    for (var controller in _scrollController) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => DealAppLayout(index: 4),
          ),
          (route) => false,
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => DealAppLayout(index: 4),
                ),
                (route) => false,
              );
            },
          ),
          title: const Text(
            '發Deal',
            style: TextStyle(fontSize: 18.0, color: Colors.white),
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
                  child: TabBar(
                    onTap: (value) async {
                      setState(() {
                        _currentPage = value;
                        _pageController.animateToPage(
                          _currentPage,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease,
                        );
                      });
                    },
                    controller: _tabController,
                    indicatorColor: AppColor.secondary,
                    tabAlignment: TabAlignment.fill,
                    tabs: [
                      Tab(
                        child: Text(
                          '待刊登',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待申請',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待完成',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待評價',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待回應',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                StreamProvider<NetworkStatus>(
                  create: (context) => NetworkStatusService().networkStatusController.stream,
                  initialData: NetworkStatus.online,
                  child: NetworkAware(
                    action: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => PostDealRecordsScreen(tabIndex: _currentPage),
                        ),
                      );
                    },
                    onlineChild: ExpandablePageView(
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
                        !_isLoading
                            ? _deals[OrderStatus.dealerPost]!.isNotEmpty
                                ? RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.9 - 40,
                                      width: MediaQuery.of(context).size.width,
                                      child: ListView.builder(
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        controller: _scrollController[0],
                                        itemCount: _deals[OrderStatus.dealerPost]!.length + 1,
                                        itemBuilder: (context, index) {
                                          if (index < _deals[OrderStatus.dealerPost]!.length) {
                                            return Column(
                                              children: [
                                                DealRecord(
                                                  order: _deals[OrderStatus.dealerPost]![index],
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(builder: (context) {
                                                        return ViewOrderScreen(
                                                          order: _deals[OrderStatus.dealerPost]![index],
                                                          canDelete: true,
                                                          floatingButtonText: Text(
                                                            '更改資料',
                                                            style: TextStyle(
                                                              color: AppColor.paragraph,
                                                            ),
                                                          ),
                                                          floatingButtonColor: AppColor.secondary.withOpacity(0.7),
                                                          floatingButtonAction: () {
                                                            Navigator.of(context).push(
                                                              MaterialPageRoute(
                                                                builder: (context) => OrderScreen(
                                                                  order: _deals[OrderStatus.dealerPost]![index],
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                          secondaryButtonText: const Text(
                                                            '確定刊登',
                                                            style: TextStyle(color: Colors.white),
                                                          ),
                                                          secondaryButtonColor: AppColor.primary.withOpacity(0.7),
                                                          secondaryButtonAction: () async {
                                                            await Order.publishDeal(
                                                                id: _deals[OrderStatus.dealerPost]![index].id);
                                                            if (context.mounted) {
                                                              Navigator.of(context).pushReplacement(
                                                                MaterialPageRoute(
                                                                  builder: (context) =>
                                                                      const PostDealRecordsScreen(tabIndex: 1),
                                                                ),
                                                              );
                                                            }
                                                          },
                                                          popupButtonColors: const [AppColor.primary, AppColor.primary],
                                                          popupButtonIcons: const [
                                                            Icons.edit_document,
                                                            Icons.check_circle_outline_outlined
                                                          ],
                                                        );
                                                      }),
                                                    );
                                                  },
                                                ),
                                                index != _deals[OrderStatus.dealerPost]!.length - 1 ||
                                                        _deals[OrderStatus.dealerPost]!.length < 4
                                                    ? const Divider(
                                                        thickness: 1.1,
                                                        height: 0,
                                                        indent: 0,
                                                      )
                                                    : Container(),
                                              ],
                                            );
                                          } else {
                                            return _hasMore[OrderStatus.dealerPost] == true
                                                ? const Padding(
                                                    padding: EdgeInsets.all(10.0),
                                                    child: Center(
                                                      child: CircularProgressIndicator.adaptive(),
                                                    ),
                                                  )
                                                : Container();
                                          }
                                        },
                                      ),
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: const NoRecord(),
                                  )
                            : Container(),
                        !_isLoading
                            ? _deals[OrderStatus.dealerApply]!.isNotEmpty
                                ? RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.9 - 40,
                                      width: MediaQuery.of(context).size.width,
                                      child: ListView.builder(
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        controller: _scrollController[1],
                                        itemCount: _deals[OrderStatus.dealerApply]!.length + 1,
                                        itemBuilder: (context, index) {
                                          if (index < _deals[OrderStatus.dealerApply]!.length) {
                                            Order order = _deals[OrderStatus.dealerApply]![index];
                                            bool applied = order.applicantsId != null && order.applicantsId!.isNotEmpty;
                                            return Column(
                                              children: [
                                                DealRecord(
                                                  order: order,
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (context) {
                                                          return ViewOrderScreen(
                                                            order: order,
                                                            floatingButtonText: Text(
                                                              applied ? '關閉任務' : '取消刊登',
                                                              style: const TextStyle(
                                                                color: Colors.white,
                                                              ),
                                                            ),
                                                            floatingButtonColor: AppColor.error.withOpacity(0.9),
                                                            floatingButtonAction: () async {
                                                              if (applied) {
                                                                String? errorMsg;

                                                                final TextEditingController controller =
                                                                    TextEditingController();
                                                                passwordDialog(
                                                                  context: context,
                                                                  title: '關閉任務',
                                                                  titleStyle: const TextStyle(
                                                                    color: Colors.black,
                                                                    fontSize: 17,
                                                                  ),
                                                                  controller: controller,
                                                                  formKey: formKey as GlobalKey<FormState>,
                                                                  validator: (value) {
                                                                    if (value == null || value.isEmpty) {
                                                                      return '密碼不得爲空';
                                                                    }
                                                                    if (errorMsg != null) {
                                                                      return errorMsg;
                                                                    }
                                                                    return null;
                                                                  },
                                                                  mainButton: ElevatedButton(
                                                                    style: ElevatedButton.styleFrom(
                                                                      elevation: 0,
                                                                      backgroundColor: AppColor.error,
                                                                    ),
                                                                    onPressed: () async {
                                                                      errorMsg = null;
                                                                      closeKeyboard();
                                                                      if (!((formKey.currentState as FormState)
                                                                          .validate())) {
                                                                        return;
                                                                      }
                                                                      await Order.closeDeal(
                                                                        id: order.id,
                                                                        password: controller.text,
                                                                      ).then((value) {
                                                                        Navigator.of(context).pop();
                                                                        Navigator.of(context).pushReplacement(
                                                                          MaterialPageRoute(
                                                                            builder: (context) => const AllRecordScreen(
                                                                              isCreatedDeals: true,
                                                                            ),
                                                                          ),
                                                                        );
                                                                      }).catchError((error) {
                                                                        setState(() {
                                                                          errorMsg = error
                                                                              .toString()
                                                                              .replaceFirst('Exception: ', '');
                                                                        });
                                                                        (formKey.currentState as FormState).validate();
                                                                      });
                                                                    },
                                                                    child: const Text(
                                                                      '確定',
                                                                      style: TextStyle(
                                                                        color: Colors.white,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                );
                                                              } else {
                                                                await Order.unpublishDeal(id: order.id);
                                                                if (context.mounted) {
                                                                  Navigator.of(context).pushReplacement(
                                                                    MaterialPageRoute(
                                                                      builder: (context) =>
                                                                          const PostDealRecordsScreen(tabIndex: 0),
                                                                    ),
                                                                  );
                                                                }
                                                              }
                                                            },
                                                            secondaryButtonText: applied
                                                                ? Text(
                                                                    '查看${(order.applicantsId?.length ?? 0) + (order.cancelApplicantsId?.length ?? 0)}個申請',
                                                                    style: TextStyle(color: AppColor.paragraph),
                                                                  )
                                                                : const Text(
                                                                    '任務費加碼',
                                                                    style: TextStyle(color: Colors.white),
                                                                  ),
                                                            secondaryButtonAction: applied
                                                                ? () {
                                                                    viewApplicationDialog(
                                                                      order: order,
                                                                      context: context,
                                                                    );
                                                                  }
                                                                : () {
                                                                    // Apply page bottom modal
                                                                    showPriceUpdateModal(
                                                                      order: order,
                                                                      originalPrice: order.price,
                                                                      formKey: formKey as GlobalKey<FormState>,
                                                                      context: context,
                                                                    );
                                                                  },
                                                            secondaryButtonColor: applied
                                                                ? AppColor.secondary.withOpacity(0.7)
                                                                : AppColor.primary.withOpacity(0.7),
                                                            popupButtonColors: const [AppColor.error, AppColor.primary],
                                                            popupButtonIcons: [
                                                              Icons.cancel_outlined,
                                                              applied ? Icons.search_rounded : Icons.add_box_outlined,
                                                            ],
                                                            reversePopup: true,
                                                          );
                                                        },
                                                      ),
                                                    );
                                                  },
                                                  enableApplicantCount: applied,
                                                ),
                                                index != _deals[OrderStatus.dealerApply]!.length - 1 ||
                                                        _deals[OrderStatus.dealerApply]!.length < 4
                                                    ? const Divider(
                                                        thickness: 1.1,
                                                        height: 0,
                                                        indent: 0,
                                                      )
                                                    : Container(),
                                              ],
                                            );
                                          } else {
                                            return _hasMore[OrderStatus.dealerApply] == true
                                                ? const Padding(
                                                    padding: EdgeInsets.all(10.0),
                                                    child: Center(
                                                      child: CircularProgressIndicator.adaptive(),
                                                    ),
                                                  )
                                                : Container();
                                          }
                                        },
                                      ),
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: const NoRecord(),
                                  )
                            : Container(),
                        !_isLoading
                            ? _deals[OrderStatus.dealerWaiting]!.isNotEmpty
                                ? RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.9 - 40,
                                      width: MediaQuery.of(context).size.width,
                                      child: ListView.builder(
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        controller: _scrollController[2],
                                        itemCount: _deals[OrderStatus.dealerWaiting]!.length + 1,
                                        itemBuilder: (context, index) {
                                          if (index < _deals[OrderStatus.dealerWaiting]!.length) {
                                            Order order = _deals[OrderStatus.dealerWaiting]![index];
                                            return Column(
                                              children: [
                                                DealRecord(
                                                  order: order,
                                                  enableReminder: true,
                                                  onTap: () async {
                                                    context.loaderOverlay.show();
                                                    Payment? payment = await Payment.fetchPaymentDetails(id: order.id);
                                                    Map<String, dynamic>? replyDetails =
                                                        await Order.getDealReplyDetails(id: order.id);
                                                    Partner partner =
                                                        (await Order.fetchApplicantsData(id: order.id))[0][0];
                                                    if (context.mounted) {
                                                      context.loaderOverlay.hide();
                                                      Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                          builder: (context) {
                                                            return WaitingDealScreen(
                                                              order: order,
                                                              payment: payment,
                                                              replyDetails: replyDetails,
                                                              partner: partner,
                                                              isOwner: true,
                                                            );
                                                          },
                                                        ),
                                                      );
                                                    }
                                                  },
                                                ),
                                                index != _deals[OrderStatus.dealerWaiting]!.length - 1 ||
                                                        _deals[OrderStatus.dealerWaiting]!.length < 4
                                                    ? const Divider(
                                                        thickness: 1.1,
                                                        height: 0,
                                                        indent: 0,
                                                      )
                                                    : Container(),
                                              ],
                                            );
                                          } else {
                                            return _hasMore[OrderStatus.dealerWaiting] == true
                                                ? const Padding(
                                                    padding: EdgeInsets.all(10.0),
                                                    child: Center(
                                                      child: CircularProgressIndicator.adaptive(),
                                                    ),
                                                  )
                                                : Container();
                                          }
                                        },
                                      ),
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: const NoRecord(),
                                  )
                            : Container(),
                        !_isLoading
                            ? _deals[OrderStatus.dealerRate]!.isNotEmpty
                                ? RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.9 - 40,
                                      width: MediaQuery.of(context).size.width,
                                      child: ListView.builder(
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        controller: _scrollController[3],
                                        itemCount: _deals[OrderStatus.dealerRate]!.length + 1,
                                        itemBuilder: (context, index) {
                                          if (index < _deals[OrderStatus.dealerRate]!.length) {
                                            Order order = _deals[OrderStatus.dealerRate]![index];
                                            return Column(
                                              children: [
                                                DealRecord(
                                                  order: order,
                                                  onTap: () async {
                                                    context.loaderOverlay.show();
                                                    Payment? payment =
                                                        (await Payment.fetchPaymentDetails(id: order.id));
                                                    Partner partner =
                                                        (await Order.fetchApplicantsData(id: order.id))[0][0];
                                                    if (context.mounted) {
                                                      Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                          builder: (context) {
                                                            return ReviewScreen(
                                                              order: order,
                                                              partner: partner,
                                                              payment: payment,
                                                              isOwner: true,
                                                            );
                                                          },
                                                        ),
                                                      );
                                                      context.loaderOverlay.hide();
                                                    }
                                                  },
                                                ),
                                                index != _deals[OrderStatus.dealerRate]!.length - 1 ||
                                                        _deals[OrderStatus.dealerRate]!.length < 4
                                                    ? const Divider(
                                                        thickness: 1.1,
                                                        height: 0,
                                                        indent: 0,
                                                      )
                                                    : Container(),
                                              ],
                                            );
                                          } else {
                                            return _hasMore[OrderStatus.dealerRate] == true
                                                ? const Padding(
                                                    padding: EdgeInsets.all(10.0),
                                                    child: Center(
                                                      child: CircularProgressIndicator.adaptive(),
                                                    ),
                                                  )
                                                : Container();
                                          }
                                        },
                                      ),
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: const NoRecord(),
                                  )
                            : Container(),
                        !_isLoading
                            ? _deals[OrderStatus.dealerReply]!.isNotEmpty
                                ? RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.9 - 40,
                                      width: MediaQuery.of(context).size.width,
                                      child: ListView.builder(
                                        physics: const AlwaysScrollableScrollPhysics(),
                                        controller: _scrollController[4],
                                        itemCount: _deals[OrderStatus.dealerReply]!.length + 1,
                                        itemBuilder: (context, index) {
                                          if (index < _deals[OrderStatus.dealerReply]!.length) {
                                            Order order = _deals[OrderStatus.dealerReply]![index];
                                            return Column(
                                              children: [
                                                DealRecord(
                                                  order: _deals[OrderStatus.dealerReply]![index],
                                                  onTap: () async {
                                                    context.loaderOverlay.show();
                                                    Map<String, dynamic>? replyDetails =
                                                        await Order.getDealReplyDetails(id: order.id);
                                                    Payment? payment;
                                                    Order? cancelledOrder;
                                                    if (replyDetails != null) {
                                                      payment = await Payment.fetchPaymentDetails(
                                                          id: replyDetails['deal_id']);
                                                      cancelledOrder =
                                                          (await Order.getDealById(id: replyDetails['deal_id']));
                                                    }
                                                    Partner partner =
                                                        (await Order.fetchApplicantsData(id: order.id))[0][0];
                                                    if (context.mounted) {
                                                      Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                          builder: (context) {
                                                            return ReplyScreen(
                                                              order: order,
                                                              partner: partner,
                                                              payment: payment,
                                                              replyDetails: replyDetails,
                                                              cancelledOrder: cancelledOrder,
                                                              isOwner: true,
                                                            );
                                                          },
                                                        ),
                                                      );
                                                      context.loaderOverlay.hide();
                                                    }
                                                  },
                                                ),
                                                index != _deals[OrderStatus.dealerReply]!.length - 1 ||
                                                        _deals[OrderStatus.dealerReply]!.length < 4
                                                    ? const Divider(
                                                        thickness: 1.1,
                                                        height: 0,
                                                        indent: 0,
                                                      )
                                                    : Container(),
                                              ],
                                            );
                                          } else {
                                            return _hasMore[OrderStatus.dealerReply] == true
                                                ? const Padding(
                                                    padding: EdgeInsets.all(10.0),
                                                    child: Center(
                                                      child: CircularProgressIndicator.adaptive(),
                                                    ),
                                                  )
                                                : Container();
                                          }
                                        },
                                      ),
                                    ),
                                  )
                                : RefreshIndicator(
                                    onRefresh: _refresh,
                                    child: const NoRecord(),
                                  )
                            : Container(),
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
                          RefreshIndicator(
                            onRefresh: _refresh,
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
}
