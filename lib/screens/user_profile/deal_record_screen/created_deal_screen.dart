import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';

import '../../../config/definition.dart';
import '../../../enums/order_status.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart' as toast;
import '../../order/order_screen.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

import 'accept_application_screen.dart';
import 'all_record_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class CreatedDealScreen extends StatefulWidget {
  final int tabindex;
  const CreatedDealScreen({super.key, required this.tabindex});

  @override
  State<CreatedDealScreen> createState() => _CreatedDealScreenState();
}

class _CreatedDealScreenState extends State<CreatedDealScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabindex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabindex,
  );

  User user = _getIt.get<User>();

  late Map<OrderStatus, List<Order>> _deals;

  final Map<OrderStatus, bool> _hasMore = {
    OrderStatus.dealerPost: true,
    OrderStatus.dealerApply: true,
    OrderStatus.dealerWaiting: true,
    OrderStatus.dealerRate: true,
    OrderStatus.dealerReply: true,
  };
  // API pagination
  final Map<OrderStatus, int> _page = {
    OrderStatus.dealerPost: 1,
    OrderStatus.dealerApply: 1,
    OrderStatus.dealerWaiting: 1,
    OrderStatus.dealerRate: 1,
    OrderStatus.dealerReply: 1,
  };
  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  List<ScrollController> _scrollController = [];

  late int _currentPage = widget.tabindex;
  late OrderStatus currentPageStatus = getStatusFromIndex(_currentPage);

  // For price update modal
  final TextEditingController _priceController = TextEditingController();

  OrderStatus getStatusFromIndex(int index) {
    switch (index) {
      case 0:
        return OrderStatus.dealerPost;
      case 1:
        return OrderStatus.dealerApply;
      case 2:
        return OrderStatus.dealerWaiting;
      case 3:
        return OrderStatus.dealerRate;
      case 4:
        return OrderStatus.dealerReply;
      default:
        return OrderStatus.dealerPost;
    }
  }

  Future<void> _fetchHistory(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;

    PaginatedData<List<Order>>? record = await User.fetchUserDealHistory(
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
    try {} catch (e) {
      toast.warn('無法取得記錄');
    }
  }

  Future<void> refresh() async {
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

  void showPriceUpdateModal(Order order, num originalPrice) async {
    num price = originalPrice;
    final GlobalKey formKey = GlobalKey<FormState>();
    _priceController.clear();
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      isScrollControlled: true,
      context: context,
      builder: (context) => StatefulBuilder(builder: (context, setState) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: SizedBox(
            height: MediaQuery.of(context).size.width * 0.7,
            child: Column(
              children: [
                const SizedBox(
                  height: 15,
                ),
                const Text(
                  '任務費加碼',
                  style: TextStyle(
                    color: AppColor.primary,
                    fontSize: 18,
                  ),
                ),
                const Divider(
                  thickness: 1.2,
                  color: AppColor.secondary,
                ),
                const SizedBox(
                  height: 5,
                ),
                Text(
                  '港幣HKD',
                  style: TextStyle(
                    color: AppColor.paragraph,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  '\$${price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.85,
                  child: Form(
                    key: formKey,
                    child: TextFormField(
                      validator: (value) {
                        if (value == null || value == '0' || value.isEmpty) {
                          return '加碼金額不得為空或為零';
                        }
                        return null;
                      },
                      controller: _priceController,
                      onChanged: (value) {
                        setState(() {
                          price =
                              originalPrice + (double.tryParse(value) ?? 0.0);
                        });
                      },
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '輸入金額...',
                        hintStyle: TextStyle(
                          color: AppColor.hint.withOpacity(0.7),
                          fontSize: 15,
                        ),
                        contentPadding: EdgeInsets.zero,
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        labelText: '加碼金額',
                        labelStyle: const TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize:
                            Size(MediaQuery.of(context).size.width * 0.42, 35),
                        backgroundColor: Colors.transparent,
                        foregroundColor: AppColor.paragraph,
                      ),
                      onPressed: () {
                        closeKeyboard();
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        '取消',
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize:
                            Size(MediaQuery.of(context).size.width * 0.42, 35),
                        elevation: 0,
                        backgroundColor: AppColor.primary,
                      ),
                      onPressed: () async {
                        if (!(formKey.currentState as FormState).validate()) {
                          return;
                        }
                        context.loaderOverlay.show();
                        await Order.priceUpdate(
                            id: order.id, price: price as double);
                        if (context.mounted) {
                          context.loaderOverlay.hide();
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) =>
                                  const CreatedDealScreen(tabindex: 1),
                            ),
                            (route) => false,
                          );
                        }
                      },
                      child: const Text(
                        '確認提交',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  void viewApplicationDialog(Order order) async {
    List<Partner> applicantList = await Order.fetchApplicantsData(id: order.id);
    if (applicantList.isEmpty) {
      return;
    }
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => SizedBox(
          height: 300,
          child: AlertDialog(
            actions: [
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize:
                      Size(MediaQuery.of(context).size.width * 0.9, 35),
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColor.paragraph,
                ),
                onPressed: () {
                  closeKeyboard();
                  Navigator.of(context).pop();
                },
                child: Text(
                  '關閉',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
            title: Column(
              children: [
                const SizedBox(
                  height: 15,
                ),
                Text(
                  '總共${order.applicantsId?.length}個申請',
                  style: const TextStyle(
                    color: AppColor.primary,
                    fontSize: 18,
                  ),
                ),
                const Divider(
                  thickness: 1.2,
                  color: AppColor.secondary,
                ),
                const SizedBox(
                  height: 5,
                ),
              ],
            ),
            titlePadding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            actionsPadding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            content: Container(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ScrollConfiguration(
                behavior: DisableScrollGlow(),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < applicantList.length; i++)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              GetTimeAgo.parse(
                                DateTime.fromMillisecondsSinceEpoch(
                                  applicantList[i].applyTimestamp! * 1000,
                                ),
                                pattern: 'yyyy-MM-dd',
                              ),
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 13,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  Icons.person,
                                  size: 18,
                                  color: AppColor.paragraph,
                                ),
                                Text(
                                  applicantList[i].username,
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.of(context).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AcceptApplicationScreen(
                                      order: order,
                                      partner: applicantList[i],
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: AppColor.secondary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: EdgeInsets.zero,
                                fixedSize: const Size(75, 5),
                              ),
                              child: Text(
                                '接受申請',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 13,
                                ),
                              ),
                            )
                          ],
                        )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _deals = {
        OrderStatus.dealerPost: [],
        OrderStatus.dealerApply: [],
        OrderStatus.dealerWaiting: [],
        OrderStatus.dealerRate: [],
        OrderStatus.dealerReply: [],
      };
      for (int i = 0; i < 5; i++) {
        await _fetchHistory(getStatusFromIndex(i));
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
        if (controller.position.maxScrollExtent == controller.offset) {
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
    _priceController.dispose();
    for (var controller in _scrollController) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).popUntil((route) => route.isFirst);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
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
                    isScrollable: true,
                    indicatorColor: AppColor.secondary,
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
                ExpandablePageView(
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
                  estimatedPageSize: MediaQuery.of(context).size.height * 0.7,
                  controller: _pageController,
                  children: [
                    !_isLoading
                        ? _deals[OrderStatus.dealerPost]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[0],
                                    itemCount:
                                        _deals[OrderStatus.dealerPost]!.length +
                                            1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerPost]!
                                              .length) {
                                        return Column(
                                          children: [
                                            DealRecord(
                                              order: _deals[OrderStatus
                                                  .dealerPost]![index],
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: (context) {
                                                    return ViewOrderScreen(
                                                      order: _deals[OrderStatus
                                                          .dealerPost]![index],
                                                      floatingButtonText: Text(
                                                        '更改資料',
                                                        style: TextStyle(
                                                          color: AppColor
                                                              .paragraph,
                                                        ),
                                                      ),
                                                      floatingButtonColor:
                                                          AppColor.secondary
                                                              .withOpacity(0.7),
                                                      floatingButtonAction: () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder:
                                                                (context) =>
                                                                    OrderScreen(
                                                              order: _deals[
                                                                      OrderStatus
                                                                          .dealerPost]![
                                                                  index],
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                      secondaryButtonText:
                                                          const Text(
                                                        '確定刊登',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                                      secondaryButtonColor:
                                                          AppColor.primary
                                                              .withOpacity(0.7),
                                                      secondaryButtonAction:
                                                          () async {
                                                        await Order.publishDeal(
                                                            id: _deals[OrderStatus
                                                                        .dealerPost]![
                                                                    index]
                                                                .id);
                                                        if (context.mounted) {
                                                          Navigator.of(context)
                                                              .pushReplacement(
                                                            MaterialPageRoute(
                                                              builder: (context) =>
                                                                  const CreatedDealScreen(
                                                                      tabindex:
                                                                          1),
                                                            ),
                                                          );
                                                        }
                                                      },
                                                    );
                                                  }),
                                                );
                                              },
                                            ),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerPost]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerPost]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerPost] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : const NoRecord()
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerApply]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[1],
                                    itemCount: _deals[OrderStatus.dealerApply]!
                                            .length +
                                        1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerApply]!
                                              .length) {
                                        return Column(
                                          children: [
                                            DealRecord(
                                              order: _deals[OrderStatus
                                                  .dealerApply]![index],
                                              onTap: () {
                                                Order order = _deals[OrderStatus
                                                    .dealerApply]![index];
                                                bool applied =
                                                    order.applicantsId != null;
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) {
                                                      return ViewOrderScreen(
                                                        order: order,
                                                        floatingButtonText:
                                                            Text(
                                                          applied
                                                              ? '關閉任務'
                                                              : '取消刊登',
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                        floatingButtonColor:
                                                            AppColor.error
                                                                .withOpacity(
                                                                    0.9),
                                                        floatingButtonAction:
                                                            () async {
                                                          if (applied) {
                                                            Dialogs
                                                                .materialDialog(
                                                              context: context,
                                                              title: '關閉任務',
                                                              msg: '確定關閉任務?',
                                                              actions: [
                                                                Container(
                                                                  height: 36,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    border:
                                                                        Border
                                                                            .all(
                                                                      color: AppColor
                                                                          .paragraph
                                                                          .withOpacity(
                                                                              0.5),
                                                                    ),
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(5),
                                                                  ),
                                                                  padding:
                                                                      EdgeInsets
                                                                          .zero,
                                                                  child:
                                                                      ElevatedButton(
                                                                    onPressed:
                                                                        () {
                                                                      Navigator.of(
                                                                              context)
                                                                          .pop();
                                                                    },
                                                                    style: ElevatedButton
                                                                        .styleFrom(
                                                                      padding:
                                                                          const EdgeInsets
                                                                              .all(
                                                                              4),
                                                                      backgroundColor:
                                                                          Colors
                                                                              .white,
                                                                      elevation:
                                                                          0,
                                                                    ),
                                                                    child: Text(
                                                                      '取消',
                                                                      style:
                                                                          TextStyle(
                                                                        color: AppColor
                                                                            .paragraph,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                ElevatedButton(
                                                                  onPressed:
                                                                      () async {
                                                                    await Order.closeDeal(
                                                                        id: order
                                                                            .id);
                                                                    if (context
                                                                        .mounted) {
                                                                      Navigator.of(
                                                                              context)
                                                                          .pushReplacement(
                                                                        MaterialPageRoute(
                                                                          builder: (context) =>
                                                                              const AllRecordScreen(),
                                                                        ),
                                                                      );
                                                                    }
                                                                  },
                                                                  style: ElevatedButton
                                                                      .styleFrom(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            4),
                                                                    backgroundColor:
                                                                        AppColor
                                                                            .error,
                                                                    elevation:
                                                                        0,
                                                                  ),
                                                                  child:
                                                                      const Text(
                                                                    '確定',
                                                                    style:
                                                                        TextStyle(
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            );
                                                          } else {
                                                            await Order
                                                                .unpublishDeal(
                                                                    id: order
                                                                        .id);
                                                            if (context
                                                                .mounted) {
                                                              Navigator.of(
                                                                      context)
                                                                  .pushReplacement(
                                                                MaterialPageRoute(
                                                                  builder: (context) =>
                                                                      const CreatedDealScreen(
                                                                          tabindex:
                                                                              0),
                                                                ),
                                                              );
                                                            }
                                                          }
                                                        },
                                                        secondaryButtonText:
                                                            applied
                                                                ? Text(
                                                                    '查看${order.applicantsId!.length}個申請',
                                                                    style: TextStyle(
                                                                        color: AppColor
                                                                            .paragraph),
                                                                  )
                                                                : const Text(
                                                                    '任務費加碼',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  ),
                                                        secondaryButtonAction:
                                                            applied
                                                                ? () {
                                                                    viewApplicationDialog(
                                                                        order);
                                                                  }
                                                                : () {
                                                                    // Apply page bottom modal
                                                                    showPriceUpdateModal(
                                                                      order,
                                                                      order
                                                                          .price,
                                                                    );
                                                                  },
                                                        secondaryButtonColor:
                                                            applied
                                                                ? AppColor
                                                                    .secondary
                                                                    .withOpacity(
                                                                        0.7)
                                                                : AppColor
                                                                    .primary
                                                                    .withOpacity(
                                                                        0.7),
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                              enableApplicantCount: true,
                                            ),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerApply]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerApply]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerApply] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : const NoRecord()
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerWaiting]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[2],
                                    itemCount:
                                        _deals[OrderStatus.dealerWaiting]!
                                                .length +
                                            1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerWaiting]!
                                              .length) {
                                        Order order = _deals[
                                            OrderStatus.dealerWaiting]![index];
                                        return Column(
                                          children: [
                                            FutureBuilder(
                                                future:
                                                    Order.fetchApplicantsData(
                                                        id: order.id),
                                                builder: (context, snapshot) {
                                                  if (snapshot.hasData) {
                                                    return DealRecord(
                                                      order: order,
                                                      onTap: () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder: (context) {
                                                              return WaitingDealScreen(
                                                                order: order,
                                                                partner: snapshot
                                                                    .data![0],
                                                              );
                                                            },
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  } else {
                                                    return Container();
                                                  }
                                                }),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerWaiting]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerWaiting]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[OrderStatus
                                                    .dealerWaiting] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : const NoRecord()
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerRate]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[3],
                                    itemCount:
                                        _deals[OrderStatus.dealerRate]!.length +
                                            1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerRate]!
                                              .length) {
                                        Order order = _deals[
                                            OrderStatus.dealerRate]![index];
                                        return Column(
                                          children: [
                                            FutureBuilder(
                                                future:
                                                    Order.fetchApplicantsData(
                                                        id: order.id),
                                                builder: (context, snapshot) {
                                                  if (snapshot.hasData) {
                                                    return DealRecord(
                                                      order: _deals[OrderStatus
                                                          .dealerRate]![index],
                                                      onTap: () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder: (context) {
                                                              return ReviewScreen(
                                                                order: order,
                                                                partner: snapshot
                                                                    .data![0],
                                                              );
                                                            },
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  } else {
                                                    return Container();
                                                  }
                                                }),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerRate]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerRate]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerRate] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: const NoRecord(),
                              )
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerReply]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[4],
                                    itemCount: _deals[OrderStatus.dealerReply]!
                                            .length +
                                        1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerReply]!
                                              .length) {
                                        return Column(
                                          children: [
                                            DealRecord(
                                              order: _deals[OrderStatus
                                                  .dealerReply]![index],
                                              onTap: () {
                                                Order order = _deals[OrderStatus
                                                    .dealerReply]![index];
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) {
                                                      return ReplyScreen(
                                                          order: order);
                                                    },
                                                  ),
                                                );
                                              },
                                            ),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerReply]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerReply]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerReply] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: const NoRecord(),
                              )
                        : Container(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
