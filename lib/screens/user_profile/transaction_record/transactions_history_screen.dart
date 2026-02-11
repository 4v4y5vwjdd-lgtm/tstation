import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../../config/definition.dart';
import '../../../enums/network_status.dart';
import '../../../enums/transaction_type.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/paginated_data.dart';
import '../../../models/transaction.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/web_withdraw_screen.dart';
import '../widgets/no_record.dart';
import 'component/record_per_month.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import 'user_verify_screen.dart';

class TransactionsHistoryScreen extends StatefulWidget {
  const TransactionsHistoryScreen({super.key});

  @override
  State<TransactionsHistoryScreen> createState() => _TransactionsHistoryScreenState();
}

class _TransactionsHistoryScreenState extends State<TransactionsHistoryScreen> {
  bool _isFetching = false;
  final User _user = GetIt.instance.get<User>();
  final List<List<Transaction>> _transactions = [];
  PaginatedData<List<List<Transaction>>>? _response;
  bool _initLoad = true;
  bool _canScroll = true;
  int _page = 1;
  final ScrollController _scrollController = ScrollController();
  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  TransactionType? selectedFilterType = TransactionType.accept;
  bool filterDate = false;

  void _scrollListener() {
    setState(() {
      if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
        _canScroll = true;
      } else {
        _canScroll = false;
      }
    });
  }

  Future<void> _selectDate(BuildContext context, DateTime initialValue) async {
    DateTime? picked = initialValue;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8),
          topRight: Radius.circular(8),
        ),
      ),
      builder: (context) {
        return Container(
          height: 250,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () async {
                      filterDate = true;
                      selectedFilterType = null;
                      _transactions.clear();
                      _isFetching = false;
                      _page = 1;
                      await _fetch(filter: picked);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                    child: Text(L10n.of(context)!.confirm),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.monthYear,
                  initialDateTime: initialValue,
                  maximumYear: DateTime.now().year,
                  onDateTimeChanged: (value) {
                    picked = value;
                    setState(() {});
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _fetch({DateTime? filter, TransactionType? type}) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<List<Transaction>>>? response;

    try {
      if (context.mounted) {
        response = await Transaction.fetchUserTransactions(
          page: _page,
          filter: filter,
          type: type,
        );
      }
      _response = response;
      if (_response != null) _transactions.addAll(_response!.data);
      setState(() {
        _page++;
        _isFetching = false;
        _initLoad = false;
      });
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
    } catch (e) {
      GetIt.instance.get<Logger>().i(e.toString());
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      filterDate = false;
      selectedFilterType = null;
      _transactions.clear();
      _isFetching = false;
      _page = 1;
    });
    await _fetch(type: selectedFilterType);
    _refreshController.refreshCompleted(resetFooterState: false);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetch(type: selectedFilterType);
      setState(() {});
      if (mounted) context.loaderOverlay.hide();
    });
    super.initState();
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
            Navigator.of(context).pop();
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
          child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService.instance.networkStream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              action: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const TransactionsHistoryScreen(),
                  ),
                );
              },
              onlineChild: _initLoad
                  ? Container()
                  : SizedBox(
                      height: MediaQuery.of(context).size.height * 0.9 - 15,
                      child: ptr.SmartRefresher(
                        enablePullDown: true,
                        enablePullUp: true,
                        onRefresh: _refresh,
                        onLoading: () {
                          _fetch(type: selectedFilterType);
                        },
                        footer: customFooter(
                          hide: !_canScroll || _transactions.isEmpty,
                        ),
                        controller: _refreshController,
                        child: ListView(
                          controller: _scrollController,
                          children: [
                            Container(
                              margin: const EdgeInsets.all(15),
                              padding: const EdgeInsets.all(15),
                              decoration: roundedBoxWithShadow,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    L10n.of(context)!.balance,
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        formatPrice2(price: _user.balance),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 18,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.end,
                                        children: [
                                          TextButton(
                                            style: TextButton.styleFrom(
                                              padding: EdgeInsets.zero,
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              minimumSize: Size.zero,
                                            ),
                                            onPressed: () async {
                                              /*final url =
                                                  'https://${AppConnectivity.appHost}/user-verify/sales-verify';
                                              GetIt.instance
                                                  .get<Logger>()
                                                  .d('url: $url');*/
                                              /*Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      WebWithdrawScreen(
                                                          approvalUrl:
                                                          url),
                                                ),
                                              );*/
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => UserVerifyScreen()
                                                ),
                                              );
                                              /*var heads = Api().defaultHeaders;
                                              heads['Origin'] = 'https://${AppConnectivity.appHost}';
                                              final res = await Api().get(
                                                headers: heads,
                                                  path:
                                                      '/user-verify/web-login');
                                              GetIt.instance
                                                  .get<Logger>()
                                                  .d('url: ${Api().host}');

                                              if (res?.success ?? false) {
                                                var setCookie = res!.details
                                                    .headers?['set-cookie'];

                                                GetIt.instance
                                                    .get<Logger>()
                                                    .d('headers: ${res.details}');
                                                if (setCookie != null) {

                                                  final match = RegExp(
                                                          r'_session=([^;]+)')
                                                      .firstMatch(setCookie);

                                                  if (match != null) {
                                                    var sessionValue =
                                                        match.group(1)!;
                                                    sessionValue = Uri.decodeComponent(sessionValue);
                                                    final domain = AppConnectivity.appHost;
                                                    GetIt.instance
                                                        .get<Logger>()
                                                        .d('domain: $domain, session: $sessionValue');
                                                    await _setWebViewCookie(
                                                      domain: '.$domain',
                                                      value: sessionValue,
                                                    );
                                                    if (!context.mounted) return;


                                                  }
                                                }
                                              }else{
                                                GetIt.instance
                                                    .get<Logger>()
                                                    .d('url: ${res?.message??''}');
                                              }*/
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                border: Border.all(color: AppColor.secondary),
                                                borderRadius: BorderRadius.circular(5),
                                              ),
                                              child: Text(
                                                L10n.of(context)!.withdraw,
                                                style: TextStyle(
                                                  color: AppColor.secondary,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          /*TextButton(
                                        onPressed: () {},
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          minimumSize: Size.zero,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: AppColor.secondary,
                                            border: Border.all(color: AppColor.secondary),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: Text(
                                            L10n.of(context)!.topUp,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      ),*/
                                        ],
                                      )
                                    ],
                                  )
                                ],
                              ),
                            ),
                            Container(
                              height: 50,
                              margin: const EdgeInsets.fromLTRB(15, 0, 15, 5),
                              child: ListView(
                                scrollDirection: Axis.horizontal,
                                children: [
                                  // 全部
                                  /*TextButton(
                                    onPressed: () {
                                      if (!filterDate && selectedFilterType == null) {
                                        return;
                                      }
                                      setState(() {
                                        filterDate = false;
                                        selectedFilterType = null;
                                        _refresh();
                                      });
                                    },
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      minimumSize: Size.zero,
                                      splashFactory: NoSplash.splashFactory,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: !filterDate && selectedFilterType == null
                                            ? AppColor.primary
                                            : Colors.transparent,
                                        border: Border.all(color: AppColor.primary),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        L10n.of(context)!.all,
                                        style: TextStyle(
                                          color: !filterDate && selectedFilterType == null
                                              ? Colors.white
                                              : AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),*/
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  for (var type in TransactionType.values) ...[
                                    TextButton(
                                      onPressed: () async {
                                        setState(() {
                                          filterDate = false;
                                          selectedFilterType = type;
                                        });
                                        _transactions.clear();
                                        _isFetching = false;
                                        _page = 1;
                                        await _fetch(type: type);
                                      },
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        minimumSize: Size.zero,
                                        splashFactory: NoSplash.splashFactory,
                                      ),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: !filterDate && type == selectedFilterType
                                              ? AppColor.primary
                                              : Colors.transparent,
                                          border: Border.all(color: AppColor.primary),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: Text(
                                          type.localizedName(),
                                          style: TextStyle(
                                            color: !filterDate && type == selectedFilterType
                                                ? Colors.white
                                                : AppColor.primary,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                  ],
                                  TextButton(
                                    onPressed: () {
                                      _selectDate(context, DateTime.now());
                                    },
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      minimumSize: Size.zero,
                                      splashFactory: NoSplash.splashFactory,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: filterDate && selectedFilterType == null
                                            ? AppColor.primary
                                            : Colors.transparent,
                                        border: Border.all(color: AppColor.primary),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        L10n.of(context)!.filter,
                                        style: TextStyle(
                                          color: filterDate && selectedFilterType == null
                                              ? Colors.white
                                              : AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (_transactions.isEmpty) ...[
                              SizedBox(
                                height: MediaQuery.of(context).size.height * 0.9 - 250,
                                child: _isFetching
                                    ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                    : const NoRecord(),
                              ),
                            ] else ...[
                              for (var tran in _transactions) ...[
                                TextButton(
                                  onPressed: () {
                                    _selectDate(context, tran[0].createTime);
                                  },
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: Size.zero,
                                  ),
                                  child: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 15),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          tran[0].createTime.month == DateTime.now().month &&
                                                  tran[0].createTime.year == DateTime.now().year
                                              ? L10n.of(context)!.thisMonth
                                              : '${tran[0].createTime.month.toString().padLeft(2, '0')}/${tran[0].createTime.year}',
                                        ),
                                        const Icon(
                                          Symbols.keyboard_arrow_down_rounded,
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                                RecordPerMonth(transactions: tran)
                              ],
                            ],
                          ],
                        ),
                      ),
                    ),
              offlineChild: Container(),
            ),
          ),
        ),
      ),
    );
  }
}

  Future<void> _setWebViewCookie({
    required String domain,
    required String value,
  }) async {
    final cookieManager = WebViewCookieManager();
    final cookie = WebViewCookie(
        name: '_session', value: value, domain: domain);
    await cookieManager.setCookie(cookie);
  }
