import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:ribbon_widget/ribbon_widget.dart';

import '../../../utils/toast.dart';
import '../../config/definition.dart';
import '../../enums/network_status.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/paginated_data.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../styles/text.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/exception.dart';
import '../../utils/network.dart';
import '../../widgets/icon_text_button.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';
import '../authentication/authentication_screen.dart';
import '../../widgets/screen/view_order_screen.dart';

import 'widgets/deal_item.dart';

GetIt _getIt = GetIt.instance;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollController = ScrollController();
  final User _user = _getIt.get<User>();

  int _page = 0;
  List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _page = 0;
      _searchNextPage().then(
        (response) => setState(() {
          _response = response;

          if (_response != null) _orders = response!.data;
        }),
      );
    });
  }

  Future<PaginatedData<List<Order>>?> _searchNextPage() async {
    _page++;
    PaginatedData<List<Order>>? response;
    try {
      response = await Order.search(query: {
        'limit': '10',
        'page': _page.toString(),
        'sort_time': 'DESC',
      });
    } on InternetConnectionException catch (_) {
    } catch (e) {
      AppToast.warn('沒有結果');
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
    return response;
  }

  bool isApplying(List<Map<String, num>>? applicantsId, int? userId) {
    if (applicantsId == null) {
      return false;
    }

    return applicantsId.any((applicantId) => applicantId.containsValue(userId));
  }

  bool isCancelledDeal(List<Map<String, num>>? cancelapplicantsId, int? userId) {
    if (cancelapplicantsId == null) {
      return false;
    }

    int count = cancelapplicantsId
        .where((cancelapplicantId) => cancelapplicantId.containsKey('id') && cancelapplicantId['id'] == userId)
        .length;
    return count >= 2;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _searchNextPage().then(
        (response) => setState(() {
          _response = response;

          if (_response != null) _orders = response!.data;
        }),
      );
      AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
    });

    // Controller for fetching on scroll
    _scrollController.addListener(() {
      if (_response == null || (_response != null && !_response!.hasNextPage())) {
        return;
      }

      if (_scrollController.position.maxScrollExtent == _scrollController.offset) {
        context.loaderOverlay.show();
        _searchNextPage().then((response) {
          if (!mounted) return;
          setState(() {
            _response = response;

            if (_response != null) _orders.addAll(_response!.data);
          });
        });
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Column(
                              children: [
                                Text(
                                  '附近',
                                  style: TextStyle(color: AppColor.paragraph),
                                ),
                                Text(
                                  'ORDER',
                                  style: TextStyle(color: AppColor.paragraph),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.yellow,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
                      child: Column(
                        children: [
                          IntrinsicHeight(
                            // VerticalDivider needs a IntrinsicHeight to properly display the divider bar
                            // see: https://stackoverflow.com/a/49388387
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconTextButton(
                                  onPress: () async {
                                    print(_user.token);
                                    print(AppLocalization.currentLocale.toString());
                                  },
                                  image: Image.asset(
                                    'assets/images/btn/nearmap.png',
                                  ),
                                  text: const Text('地圖顯示'),
                                ),
                                const VerticalDivider(
                                  thickness: 1.5,
                                  color: AppColor.secondary,
                                ),
                                IconTextButton(
                                  onPress: () async {},
                                  image: Image.asset(
                                    'assets/images/btn/nearinfo.png',
                                  ),
                                  text: const Text('資料顯示'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                color: AppColor.primary,
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(10, 5, 0, 0),
                        child: WhiteText(
                          '快速搜尋',
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              fixedSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/search.png',
                                  height: 25,
                                ),
                                const Text(
                                  '搜尋',
                                  style: TextStyle(
                                    color: AppColor.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              fixedSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/cat.png',
                                  height: 25,
                                ),
                                const Text(
                                  '類別',
                                  style: TextStyle(color: AppColor.primary),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              fixedSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/area.png',
                                  height: 25,
                                ),
                                const Text(
                                  '區域',
                                  style: TextStyle(color: AppColor.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(8, 0, 0, 0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.watch_later_outlined,
                              color: Colors.yellow,
                            ),
                            Text('最新', style: TextStyle(color: AppColor.primary)),
                          ],
                        )
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: Row(
                              children: [
                                const GreyText('更多'),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: AppColor.paragraph,
                                  size: 12,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
              const Divider(
                thickness: 1.2,
                height: 0,
              ),
              StreamProvider<NetworkStatus>(
                create: (context) => NetworkStatusService().networkStatusController.stream,
                initialData: NetworkStatus.online,
                child: NetworkAware(
                  action: () {
                    // Call initState again -> refresh the page to fetch the data again when connected
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => DealAppLayout(index: 0),
                      ),
                      (route) => false,
                    );
                  },
                  onlineChild: ListView.builder(
                    shrinkWrap: true,
                    primary: false,
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      Order order = _orders[index];
                      int priceHistoryLength = order.priceHistory.length;
                      bool isPriceUpdated =
                          priceHistoryLength > 1 && order.priceHistory[priceHistoryLength - 2]['price']! < order.price;
                      bool isOwner = order.ownerId == _user.id;
                      bool apply = isApplying(
                        order.applicantsId,
                        _user.id,
                      );
                      bool cancelledDeal = isCancelledDeal(
                        order.cancelApplicantsId,
                        _user.id,
                      );

                      return Ribbon(
                        /// Small length to minimize Ribbon size to make it seems that it is not rendered,
                        /// as the plugin does not include option to hide itself
                        farLength: isPriceUpdated ? 48 : 0.1,
                        nearLength: 0,
                        title: isPriceUpdated ? L10n.of(context)!.extra : '',
                        titleStyle: TextStyle(
                          fontSize: 12,
                          color: AppColor.paragraph,
                          fontWeight: FontWeight.bold,
                        ),
                        color: AppColor.secondary,
                        child: DealItem(
                          order: order,
                          isLast: order == _orders.last,
                          onTap: isOwner
                              ? () async {
                                  await pagePresetByStatus(
                                    order: order,
                                    user: _user,
                                    isCreatedDeals: true,
                                    context: context,
                                  ).then((page) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => page,
                                      ),
                                    );
                                  });
                                }
                              : () {
                                  Order.viewDeal(id: order.id);
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => ViewOrderScreen(
                                        order: order,
                                        floatingButtonColor: !isOwner
                                            ? apply || cancelledDeal
                                                ? AppColor.paragraph.withOpacity(0.3)
                                                : AppColor.primary
                                            : null,
                                        reportable: true,
                                        floatingButtonText: !isOwner
                                            ? apply
                                                ? Text(
                                                    L10n.of(context)!.applied,
                                                    style: TextStyle(
                                                      color: AppColor.paragraph.withOpacity(0.7),
                                                    ),
                                                  )
                                                : cancelledDeal
                                                    ? Text(
                                                        '無法申請',
                                                        style: TextStyle(
                                                          color: AppColor.paragraph.withOpacity(0.7),
                                                        ),
                                                      )
                                                    : Text(
                                                        L10n.of(context)!.apply,
                                                        style: const TextStyle(
                                                          color: Colors.white,
                                                        ),
                                                      )
                                            : null,
                                        floatingButtonAction: !isOwner
                                            ? apply || cancelledDeal
                                                ? null
                                                : () async {
                                                    if (!_user.isLoggedIn) {
                                                      AppToast.warn('您尚未登入');
                                                      Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                          builder: (context) => const AuthenticationScreen(),
                                                        ),
                                                      );
                                                      return;
                                                    }
                                                    applyConfirmationDialog(
                                                      context: context,
                                                      order: order,
                                                    );
                                                  }
                                            : null,
                                        btnDescription: cancelledDeal ? '*您已經取消申請過兩次 / 您或發DEAL者曾經取消合作過該DEAL:' : null,
                                      ),
                                    ),
                                  );
                                },
                        ),
                      );
                    },
                  ),
                  offlineChild: Container(),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
