import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../../enums/apply_status.dart';
import '../../../../enums/network_status.dart';
import '../../../../exceptions/no_internet_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/paginated_data.dart';
import '../../../../models/partner.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/network.dart';
import '../../../../utils/package.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/layout_box.dart';
import '../../../../widgets/network_aware.dart';
import '../../widgets/deal_record.dart';
import '../partner_details_screen.dart';

import 'accept_application_screen.dart';

/// Application list screen
class ApplicationSelectionScreen extends StatefulWidget {
  final Order order;
  const ApplicationSelectionScreen({super.key, required this.order});

  @override
  State<ApplicationSelectionScreen> createState() => _ApplicationSelectionScreenState();
}

class _ApplicationSelectionScreenState extends State<ApplicationSelectionScreen> {
  final List<Partner> _applicants = [];
  int _page = 1;
  bool _isFetching = false;
  late int applicantListLength = widget.order.applicantsId?.length ?? 0;

  PaginatedData<List<Partner>>? _response;

  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  Future<void> _fetch() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Partner>>? response;
    try {
      if (context.mounted) {
        response = await Order.fetchApplicantsData(
          id: widget.order.id,
          page: _page,
        );
      }
      _response = response;
      if (_response != null) _applicants.addAll(_response!.data);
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
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _applicants.clear();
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
      print(_applicants);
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
          L10n.of(context)!.selectDoer,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                LayoutBox(
                  title: L10n.of(context)!.dealDetail,
                  child: DealRecord(
                    order: widget.order,
                    disableDate: true,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: L10n.of(context)!.totalApplication(applicantListLength),
                  child: StreamProvider<NetworkStatus>(
                    create: (context) => NetworkStatusService.instance.networkStream,
                    initialData: NetworkStatus.online,
                    child: NetworkAware(
                      onlineChild: SizedBox(
                        height: _applicants.isNotEmpty && _applicants.length < 7 && !_isFetching
                            ? _applicants.length * 70
                            : MediaQuery.of(context).size.height * 0.2,
                        child: ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          dragStartBehavior: DragStartBehavior.down,
                          onRefresh: _refresh,
                          onLoading: _fetch,
                          controller: _refreshController,
                          footer: customFooter(
                            hide: !canScroll,
                          ),
                          child: _isFetching
                              ? Container()
                              : _applicants.isEmpty
                                  ? SizedBox(
                                      height: MediaQuery.of(context).size.height * 0.2,
                                      child: Center(
                                        child: Text(
                                          '未有申請者',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      controller: _scrollController,
                                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                                      itemCount: _applicants.length,
                                      itemBuilder: (context, index) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 14),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.only(left: 8.0),
                                                child: ElevatedButton(
                                                  onPressed: () async{
                                                    // debugPrint(_applicants[index].applyStatus.name);
                                                    final order = await Order.getDealById(ids: widget.order.id, context: context) as Order;
                                                    if (order.statusId == 14 && order.acceptStatusId == 21) {
                                                      if(!context.mounted)return;
                                                      genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.hadAccept);
                                                      return;
                                                    }else{
                                                      if(!context.mounted)return;
                                                      Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                          builder: (context) => AcceptApplicationScreen(
                                                            order: widget.order,
                                                            partner: _applicants[index],
                                                          ),
                                                        ),
                                                      );
                                                    }
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    elevation: 0,
                                                    backgroundColor: _applicants[index].applyStatus == ApplyStatus.applying
                                                        ? AppColor.secondary
                                                        : AppColor.paragraph.withOpacity(0.3),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(5),
                                                    ),
                                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                    padding: EdgeInsets.zero,
                                                    minimumSize: const Size(60, 30),
                                                  ),
                                                  child: Text(
                                                    _applicants[index].applyStatus == ApplyStatus.applying
                                                        ? L10n.of(context)!.accept
                                                        : L10n.of(context)!.cancelled,
                                                    style: TextStyle(
                                                      color:
                                                          _applicants[index].applyStatus == ApplyStatus.applying ? Colors.white : AppColor.paragraph,
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w400,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                              GestureDetector(
                                                onTap: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (context) => PartnerDetailsScreen(partner: _applicants[index]),
                                                    ),
                                                  );
                                                },
                                                child: Container(
                                                  margin: const EdgeInsets.only(right: 8),
                                                  color: Colors.transparent,
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        margin: EdgeInsets.only(right: MediaQuery.of(context).size.width * 0.09),
                                                        width: MediaQuery.of(context).size.width * 0.4,
                                                        child: Column(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                  Icons.person,
                                                                  size: 18,
                                                                  color: AppColor.primary,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    _applicants[index].username,
                                                                    style: TextStyle(
                                                                      color: AppColor.primary,
                                                                      fontSize: 13,
                                                                    ),
                                                                    overflow: TextOverflow.ellipsis,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            const SizedBox(
                                                              height: 5,
                                                            ),
                                                            if (_applicants[index].applyStatus == ApplyStatus.applying)
                                                              Row(
                                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                                children: [
                                                                  Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text: L10n.of(context)!.good,
                                                                          style: TextStyle(
                                                                            color: AppColor.paragraph,
                                                                          ),
                                                                        ),
                                                                        const WidgetSpan(
                                                                          child: SizedBox(width: 2),
                                                                        ),
                                                                        TextSpan(
                                                                          text: countEstimate(_applicants[index].scores?['accept']['good']),
                                                                          style: TextStyle(
                                                                            color: AppColor.primary,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    style: const TextStyle(
                                                                      fontSize: 12,
                                                                    ),
                                                                  ),
                                                                  Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text: L10n.of(context)!.mid,
                                                                          style: TextStyle(
                                                                            color: AppColor.paragraph,
                                                                          ),
                                                                        ),
                                                                        const WidgetSpan(
                                                                          child: SizedBox(width: 2),
                                                                        ),
                                                                        TextSpan(
                                                                          text: countEstimate(_applicants[index].scores?['accept']['mid']),
                                                                          style: TextStyle(
                                                                            color: AppColor.primary,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    style: const TextStyle(
                                                                      fontSize: 12,
                                                                    ),
                                                                  ),
                                                                  Text.rich(
                                                                    TextSpan(
                                                                      children: [
                                                                        TextSpan(
                                                                          text: L10n.of(context)!.bad,
                                                                          style: TextStyle(
                                                                            color: AppColor.paragraph,
                                                                          ),
                                                                        ),
                                                                        const WidgetSpan(
                                                                          child: SizedBox(width: 2),
                                                                        ),
                                                                        TextSpan(
                                                                          text: countEstimate(_applicants[index].scores?['accept']['bad']),
                                                                          style: TextStyle(
                                                                            color: AppColor.primary,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                    style: const TextStyle(
                                                                      fontSize: 12,
                                                                    ),
                                                                  ),
                                                                ],
                                                              )
                                                          ],
                                                        ),
                                                      ),
                                                      Column(
                                                        children: [
                                                          SizedBox(
                                                            width: MediaQuery.of(context).size.width * 0.15,
                                                            child: Text(
                                                              timeAgoDisplay(
                                                                DateTime.fromMillisecondsSinceEpoch(
                                                                  _applicants[index].applyTimestamp! * 1000,
                                                                ),
                                                              ),
                                                              style: TextStyle(
                                                                color: AppColor.paragraph,
                                                                fontSize: 10,
                                                              ),
                                                              maxLines: 1,
                                                              overflow: TextOverflow.fade,
                                                              softWrap: false,
                                                              textAlign: TextAlign.center,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            height: 5,
                                                          ),
                                                          Icon(
                                                            Icons.arrow_forward_ios,
                                                            size: 15,
                                                            color: AppColor.paragraph,
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                        ),
                      ),
                      offlineChild: Container(),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
