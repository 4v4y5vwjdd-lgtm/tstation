import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:ribbon_widget/ribbon_widget.dart';

import '../../../config/definition.dart';
import '../../../enums/network_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../utils/package.dart';
import '../../authentication/authentication_screen.dart';
import 'deal_item.dart';
import '../../search/enums/sorting_option.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/location.dart';
import '../../../utils/network.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/view_order_screen.dart';

class DealListScreen extends StatefulWidget {
  final SortingOption option;
  const DealListScreen({super.key, required this.option});

  @override
  State<DealListScreen> createState() => _DealListScreenState();
}

class _DealListScreenState extends State<DealListScreen> {
  final User _user = GetIt.instance.get<User>();
  final List<Order> _orders = [];
  int _page = 1;
  bool _isFetching = false;
  PaginatedData<List<Order>>? _response;
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _isFetching = false;
      _page = 1;
    });
    _search();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  Future<void> _search() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      Map<String, String> query = {
        'limit': '10',
        'page': _page.toString(),
        'country_code': AppLocalization.currentCountryCode!,
      };
      if (widget.option == SortingOption.distance) {
        query['sort_distance'] = 'ASC';
        Position? currentPosition = await getCurrentPosition().onError(
          (error, stackTrace) {
            context.loaderOverlay.hide();
            AppToast.info(error.toString());
            return;
          },
        );
        ;
        query['pos_lat'] = currentPosition!.latitude.toString();
        query['pos_lng'] = currentPosition.longitude.toString();
      } else if (widget.option == SortingOption.time) {
        query['sort_time'] = 'DESC';
      }
      if (context.mounted) response = await Order.search(context, query: query);
      _response = response;
      if (_response != null) _orders.addAll(_response!.data);
      setState(() {
        _page++;
        _isFetching = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }
    } on InternetConnectionException catch (_) {
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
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
      _search();
      if (context.mounted) {
        AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return StreamProvider<NetworkStatus>(
      create: (context) => NetworkStatusService().networkStatusController.stream,
      initialData: NetworkStatus.online,
      child: NetworkAware(
        action: () {
          // Call initState again -> refresh the page to fetch the data again when connected
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => DealAppLayout(index: widget.option == SortingOption.time ? 2 : 3),
            ),
            (route) => false,
          );
        },
        onlineChild: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SmartRefresher(
            controller: _refreshController,
            enablePullDown: true,
            enablePullUp: true,
            onRefresh: _refresh,
            onLoading: _search,
            footer: customFooter(
              hide: _orders.isNotEmpty && _orders.length < 4,
            ),
            child: ListView.builder(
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
                    onTap: isOwner
                        ? () async {
                            await pagePresetByStatus(
                              context: context,
                              order: order,
                              user: _user,
                              isCreatedDeals: true,
                            ).then((page) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => page,
                                ),
                              );
                            });
                          }
                        : () {
                            Order.viewDeal(context, id: order.id);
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
                                                fontSize: 13,
                                              ),
                                            )
                                          : cancelledDeal
                                              ? Text(
                                                  L10n.of(context)!.cannotApply,
                                                  style: TextStyle(
                                                    color: AppColor.paragraph.withOpacity(0.7),
                                                    fontSize: 13,
                                                  ),
                                                )
                                              : Text(
                                                  L10n.of(context)!.apply,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 13,
                                                  ),
                                                )
                                      : null,
                                  floatingButtonAction: !isOwner
                                      ? apply || cancelledDeal
                                          ? null
                                          : () async {
                                              if (!_user.isLoggedIn) {
                                                AppToast.warn(L10n.of(context)!.notLoggedIn);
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
                                  btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
                                ),
                              ),
                            );
                          },
                  ),
                );
              },
            ),
          ),
        ),
        offlineChild: Container(),
      ),
    );
  }
}
