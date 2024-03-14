import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../enums/network_status.dart';
import '../../../enums/payment_type.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/paginated_data.dart';
import '../../../models/payment.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/no_record.dart';
import 'widget/payment_record.dart';

class PaymentHistoryScreen extends StatefulWidget {
  const PaymentHistoryScreen({super.key});

  @override
  State<PaymentHistoryScreen> createState() => _PaymentHistoryScreenState();
}

class _PaymentHistoryScreenState extends State<PaymentHistoryScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
  );
  late final PageController _pageController = PageController(
    initialPage: 0,
  );

  final Map<PaymentType, List<Payment>> _payments = {
    PaymentType.pay: [],
    PaymentType.receive: [],
    PaymentType.refund: [],
  };
  final Map<PaymentType, RefreshController> _refreshController = {
    PaymentType.pay: RefreshController(),
    PaymentType.receive: RefreshController(),
    PaymentType.refund: RefreshController(),
  };
  final Map<PaymentType, double> _totalAmount = {
    PaymentType.pay: 0,
    PaymentType.receive: 0,
    PaymentType.refund: 0,
  };

  int _currentPage = 0;
  PaginatedData<List<Payment>>? _response;
  final Map<PaymentType, int> _page = {
    PaymentType.pay: 1,
    PaymentType.receive: 1,
    PaymentType.refund: 1,
  };

  final List<bool> _canScroll = List.filled(5, false);
  final List<ScrollController> _scrollController = List.generate(5, (_) => ScrollController());
  final Map<PaymentType, bool> _isFetching = Map.fromEntries(
    PaymentType.values.map((type) => MapEntry(type, false)),
  );
  Future<void> _fetch(PaymentType type) async {
    if (_isFetching[type]!) return;
    _isFetching[type] = true;
    PaginatedData<List<Payment>>? response;
    try {
      if (context.mounted) {
        response = await User.fetchPaymentHistory(
          type: type,
          page: _page[type]!,
          callback: (amount) {
            setState(() {
              _totalAmount[type] = amount;
            });
          },
        );
      }
      _response = response;
      if (_response != null) _payments[type]!.addAll(_response!.data);
      setState(() {
        _page.update(
          type,
          (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching[type] = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController[type]!.loadNoData();
      } else {
        _refreshController[type]!.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
    } catch (e) {
      if (mounted) AppToast.warn(L10n.of(context)!.unknownError);
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _payments[PaymentType.values[_currentPage]]!.clear();
      _isFetching[PaymentType.values[_currentPage]] = false;
      _page.update(
        PaymentType.values[_currentPage],
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    await _fetch(PaymentType.values[_currentPage]);
    _refreshController[PaymentType.values[_currentPage]]!.refreshCompleted(resetFooterState: false);
  }

  void _scrollListener() {
    if (_scrollController[_currentPage].hasClients && _scrollController[_currentPage].position.maxScrollExtent > 0) {
      _canScroll[_currentPage] = true;
    } else {
      _canScroll[_currentPage] = false;
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      // for (PaymentType type in PaymentType.values) {
      //   await _fetch(type);
      // }
      if (context.mounted) context.loaderOverlay.hide();
    });
    super.initState();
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
            L10n.of(context)!.paymentRecord,
            style: const TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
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
                      textTheme: GoogleFonts.getTextTheme(Global.settings['google_font_family']).merge(
                        const TextTheme(
                          bodySmall: TextStyle(letterSpacing: -0.3),
                          bodyMedium: TextStyle(letterSpacing: -0.3),
                          bodyLarge: TextStyle(letterSpacing: -0.3),
                        ),
                      ),
                    ),
                    child: TabBar(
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
                      tabAlignment: TabAlignment.fill,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelPadding: EdgeInsets.zero,
                      tabs: [
                        Tab(
                          child: Text(
                            L10n.of(context)!.pay,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.paragraph,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Tab(
                          child: Text(
                            L10n.of(context)!.receive,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.paragraph,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                        Tab(
                          child: Text(
                            L10n.of(context)!.refund,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.paragraph,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                StreamProvider<NetworkStatus>(
                  create: (context) => NetworkStatusService.instance.networkStream,
                  initialData: NetworkStatus.online,
                  child: NetworkAware(
                    onlineChild: ExpandablePageView(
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                '${L10n.of(context)!.totalPay}: \$${_totalAmount[PaymentType.pay].toString()}',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.9 - 90,
                              child: SmartRefresher(
                                enablePullDown: true,
                                enablePullUp: true,
                                onRefresh: _refresh,
                                onLoading: () {
                                  _fetch(PaymentType.pay);
                                },
                                footer: customFooter(
                                  hide: !_canScroll[0],
                                ),
                                controller: _refreshController[PaymentType.pay]!,
                                child: _isFetching[PaymentType.pay]!
                                    ? Container()
                                    : _payments[PaymentType.pay]!.isEmpty
                                        ? const NoRecord()
                                        : ListView.builder(
                                            controller: _scrollController[0],
                                            itemCount: _payments[PaymentType.pay]!.length,
                                            itemBuilder: (context, index) {
                                              Payment payment = _payments[PaymentType.pay]![index];
                                              return PaymentRecord(
                                                payment: payment,
                                                isOwner: true,
                                              );
                                            },
                                          ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                '${L10n.of(context)!.totalReceive}: \$${_totalAmount[PaymentType.receive].toString()}',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.9 - 90,
                              child: SmartRefresher(
                                enablePullDown: true,
                                enablePullUp: true,
                                onRefresh: _refresh,
                                onLoading: () {
                                  _fetch(PaymentType.receive);
                                },
                                footer: customFooter(
                                  hide: !_canScroll[1] || _payments[PaymentType.receive]!.isEmpty,
                                ),
                                controller: _refreshController[PaymentType.receive]!,
                                child: _isFetching[PaymentType.receive]!
                                    ? Container()
                                    : _payments[PaymentType.receive]!.isEmpty
                                        ? const NoRecord()
                                        : ListView.builder(
                                            controller: _scrollController[1],
                                            itemCount: _payments[PaymentType.receive]!.length,
                                            itemBuilder: (context, index) {
                                              Payment payment = _payments[PaymentType.receive]![index];
                                              return PaymentRecord(
                                                payment: payment,
                                                isOwner: false,
                                              );
                                            },
                                          ),
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Text(
                                '${L10n.of(context)!.totalRefund}: \$${_totalAmount[PaymentType.refund].toString()}',
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.9 - 90,
                              child: SmartRefresher(
                                enablePullDown: true,
                                enablePullUp: true,
                                onRefresh: _refresh,
                                onLoading: () {
                                  _fetch(PaymentType.refund);
                                },
                                footer: customFooter(
                                  hide: !_canScroll[2] || _payments[PaymentType.receive]!.isEmpty,
                                ),
                                controller: _refreshController[PaymentType.refund]!,
                                child: _isFetching[PaymentType.refund]!
                                    ? Container()
                                    : _payments[PaymentType.refund]!.isEmpty
                                        ? const NoRecord()
                                        : ListView.builder(
                                            controller: _scrollController[2],
                                            itemCount: _payments[PaymentType.refund]!.length,
                                            itemBuilder: (context, index) {
                                              Payment payment = _payments[PaymentType.refund]![index];
                                              return PaymentRecord(
                                                payment: payment,
                                                isOwner: true,
                                              );
                                            },
                                          ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    offlineChild: Container(),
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
