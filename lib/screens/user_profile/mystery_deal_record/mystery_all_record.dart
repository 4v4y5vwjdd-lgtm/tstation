import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../enums/mystery_deal_status.dart';
import '../../../enums/network_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../../order/apis/mystery_api.dart';
import '../deal_record/mystery_applications_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/no_record.dart';

GetIt _getIt = GetIt.instance;
final _logger = _getIt.get<Logger>();

/// 发盲盒全部记录
class MysteryAllRecord extends StatefulWidget {
  const MysteryAllRecord({super.key,});

  @override
  State<MysteryAllRecord> createState() => _MysteryAllRecordState();
}

class _MysteryAllRecordState extends State<MysteryAllRecord> {
  final List<MysteryDeal> _orders = [];

  int _page = 1; // API pagination
  bool _isFetching = false; // Scroll fetching loading
  PaginatedData<List<MysteryDeal>>? _response;
  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  User user = _getIt.get<User>();

  Future<void> _fetch() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<MysteryDeal>>? response;
    try {
      if (context.mounted) {
        response = await MysteryApi.getMyMysteryDeals(page: _page);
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
      _orders.clear();
      _isFetching = false;
      _page = 1;
    });
    await _fetch();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetch();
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
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: Text(
         L10n.of(context)!.sellMystery2,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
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
              onlineChild: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.9,
                child: ptr.SmartRefresher(
                  enablePullDown: true,
                  enablePullUp: true,
                  onRefresh: _refresh,
                  onLoading: _fetch,
                  controller: _refreshController,
                  footer: customFooter(
                    hide: !canScroll,
                  ),
                  child: _isFetching
                      ? Container()
                      : _orders.isEmpty
                      ? const NoRecord()
                      : ListView.builder(
                    controller: _scrollController,
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      MysteryDeal deal = _orders[index];
                      MysteryDealStatus status = MysteryDealStatus.fromId(deal.statusId!);
                      return Column(
                        children: [
                          if (deal.statusId! != 3) // 下架(删除)
                            MysteryDealRecord(
                              deal: deal,
                              showBorder: true,
                              displayStatus: status.getLocalizedLabel(context),
                              onTap: () async {
                                final page = getWidgetByStatus(deal);
                                if (context.mounted && page != null) {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => page,
                                    ),
                                  );
                                }
                              },
                            ),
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

  Widget? getWidgetByStatus(MysteryDeal deal){
    if(deal.statusId == MysteryDealStatus.post.id){
      return MysteryApplicantsScreen(deal: deal,);
    }else if(deal.statusId == MysteryDealStatus.pending.id){
      return const PostMysteryScreen(tabIndex: 0);
    }else{ // 已下架
      return null;
    }

  }
}
