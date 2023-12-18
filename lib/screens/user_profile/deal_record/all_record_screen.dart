import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../enums/network_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

GetIt _getIt = GetIt.instance;

class AllRecordScreen extends StatefulWidget {
  final bool isCreatedDeals;
  const AllRecordScreen({
    super.key,
    required this.isCreatedDeals,
  });

  @override
  State<AllRecordScreen> createState() => _AllRecordScreenState();
}

class _AllRecordScreenState extends State<AllRecordScreen> {
  final List<Order> _orders = [];

  int _page = 1; // API pagination
  bool _isFetching = false; // Scroll fetching loading
  final ScrollController _scrollController = ScrollController();
  PaginatedData<List<Order>>? _response;
  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);

  User user = _getIt.get<User>();

  Future<void> _fetch() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      if (context.mounted) {
        response = widget.isCreatedDeals
            ? await User.fetchUserDealHistory(
                context,
                userId: user.id!,
                page: _page,
              )
            : await User.fetchUserAcceptDealHistory(
                context,
                userId: user.id!,
                page: _page,
              );
      }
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
      // Handled by NetworkAware widget
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _isFetching = false;
      _page = 1;
    });
    _fetch();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetch();
      if (context.mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: Text(
          widget.isCreatedDeals ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService().networkStatusController.stream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              onlineChild: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.9,
                child: ptr.SmartRefresher(
                  enablePullDown: true,
                  enablePullUp: true,
                  onRefresh: _refresh,
                  onLoading: _fetch,
                  controller: _refreshController,
                  footer: buildCustomFooter(
                    hide: _orders.isNotEmpty && _orders.length < 4,
                  ),
                  child: ListView.builder(
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      return Column(
                        children: [
                          DealRecord(
                            order: _orders[index],
                            displayStatus:
                                widget.isCreatedDeals ? _orders[index].statusName : _orders[index].acceptStatusName,
                            onTap: () async {
                              Widget page = await pagePresetByStatus(
                                order: _orders[index],
                                user: user,
                                isCreatedDeals: widget.isCreatedDeals,
                                context: context,
                              );
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => page,
                                  ),
                                );
                              }
                            },
                          ),
                          index != _orders.length - 1 || _orders.length < 4
                              ? const Divider(
                                  thickness: 1.1,
                                  height: 0,
                                  indent: 0,
                                )
                              : Container(),
                        ],
                      );
                    },
                  ),
                ),
              ),
              offlineChild: RefreshIndicator(
                onRefresh: _refresh,
                child: const NoRecord(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
