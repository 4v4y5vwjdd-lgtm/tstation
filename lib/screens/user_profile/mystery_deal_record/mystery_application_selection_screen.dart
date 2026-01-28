import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../../enums/apply_status.dart';
import '../../../../enums/network_status.dart';
import '../../../../exceptions/no_internet_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/paginated_data.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/network.dart';
import '../../../../utils/package.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/layout_box.dart';
import '../../../../widgets/network_aware.dart';
import '../../../enums/sort_options.dart';
import '../../../models/mystery_applicant.dart';
import '../../../models/mystery_deal.dart';
import '../../../utils/dialog.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/partner_details_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import 'mystery_order_detail_screen.dart';


/// Application list screen
class MysteryApplicationSelectionScreen extends StatefulWidget {
  final MysteryDeal deal;
  const MysteryApplicationSelectionScreen({super.key, required this.deal});

  @override
  State<MysteryApplicationSelectionScreen> createState() => _MysteryApplicationSelectionScreenState();
}

class _MysteryApplicationSelectionScreenState extends State<MysteryApplicationSelectionScreen> {
  final List<MysteryApplicant> _applicants = [];
  int _page = 1;
  bool _isFetching = false;
  late int applicantListLength = 0;
  SortOption? _currentSort;

  PaginatedData<List<MysteryApplicant>>? _response;

  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  Future<void> _fetch() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<MysteryApplicant>>? response;
    try {
      if (context.mounted) {
        response = await MysteryOrderApi.getApplicantsData(
          dealId: widget.deal.id,
          page: _page,
          option: _currentSort
        );
      }
      _response = response;
      if (_response != null) _applicants.addAll(_response!.data);
      setState(() {
        applicantListLength = response!.total;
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
      GetIt.instance.get<Logger>().e(e.toString());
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
          L10n.of(context)!.chosePartner,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          LayoutBox(
            title: widget.deal.isMystery ? L10n.of(context)!.mysteryDetail : L10n.of(context)!.serviceDetail,
            child:Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                widget.deal.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColor.primary,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          _buildSummaryBar(),
          Expanded(child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService.instance.networkStream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              onlineChild: SizedBox(
                height: _applicants.isNotEmpty && _applicants.length < 7 && !_isFetching
                    ? _applicants.length * 130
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
                        L10n.of(context)!.noApplicants,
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
                      /*return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(left: 8.0),
                                          child: ElevatedButton(
                                            onPressed: () {
                                              if (_applicants[index].partner.applyStatus == ApplyStatus.applying) {
                                                // GetIt.instance.get<Logger>().d('click');
                                                showConfirmDialog(context: context, title:  L10n.of(context)!.acceptCooperation, msg:  L10n.of(context)!.confirmCooperation, onConfirm: ()async{
                                                  final res = await MysteryOrderApi.acceptById(_applicants[index].order.id);
                                                  if(context.mounted){
                                                    Navigator.of(context).push(MaterialPageRoute(builder: (_)=>PostMysteryScreen(tabIndex: 2)));
                                                  }
                                                });
                                              }
                                            },
                                            style: ElevatedButton.styleFrom(
                                              elevation: 0,
                                              backgroundColor: _applicants[index].partner.applyStatus == ApplyStatus.applying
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
                                              _applicants[index].partner.applyStatus == ApplyStatus.applying
                                                  ? L10n.of(context)!.accept
                                                  : L10n.of(context)!.cancelled,
                                              style: TextStyle(
                                                color:
                                                _applicants[index].partner.applyStatus == ApplyStatus.applying ? Colors.white : AppColor.paragraph,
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
                                                builder: (context) => PartnerDetailsScreen(partner: _applicants[index].partner),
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
                                                              _applicants[index].partner.username,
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
                                                      if (_applicants[index].partner.applyStatus == ApplyStatus.applying)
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
                                                                    text: countEstimate(_applicants[index].partner.scores?['accept']['good']),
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
                                                                    text: countEstimate(_applicants[index].partner.scores?['accept']['mid']),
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
                                                                    text: countEstimate(_applicants[index].partner.scores?['accept']['bad']),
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
                                                            _applicants[index].partner.applyTimestamp! * 1000,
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
                                  ),
                                  if(!widget.deal.isMystery)...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                                        children: [
                                          _buildDataVerticalItem('人数', '${_applicants[index].order.applicantCount} 人'),
                                          _buildDataVerticalItem('时长', '${_applicants[index].order.applicantTime} 小时'),
                                          _buildDataVerticalItem('价钱', formatPrice2(price: _applicants[index].order.price)),
                                        ],
                                      ),
                                    ),
                                  ]
                                ],
                              );*/
                      final applicant = _applicants[index];
                      if(widget.deal.isMystery){
                        return _buildMysteryApplicantCard(applicant);
                      }
                      return _buildApplicantCard(applicant);
                    },
                  ),
                ),
              ),
              offlineChild: Container(),
            ),
          ))
        ],
      ),
    );
  }
  Widget _buildDataVerticalItem(String title, String value, {Color? color}) {
    return Row(
      children: [
        // 上方文字描述
        Text(
          title,
          style: TextStyle(
            color: AppColor.paragraph.withOpacity(0.6),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        // 下方具体数值
        Text(
          value,
          style: TextStyle(
            color: color ?? AppColor.primary,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 内容/要求
  Widget _buildLongTextItem(String label, String content) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ', style: TextStyle(color: AppColor.paragraph, fontSize: 13, fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(
            content,
            style: const TextStyle(color: Colors.black87, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // 评分项
  Widget _buildScoreItem(String label, String value) {
    return Row(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: AppColor.paragraph)),
        const SizedBox(width: 2),
        Text(value, style: TextStyle(fontSize: 12, color: AppColor.primary, fontWeight: FontWeight.bold)),
      ],
    );
  }
  // 2. 申请者卡片
  Widget _buildApplicantCard(MysteryApplicant applicant) {
    return GestureDetector(
      onTap: ()async{
        context.loaderOverlay.show();
        final deal = await MysteryApi.getDealById(id: applicant.order.mysteryId);
        if(!mounted)return;
        context.loaderOverlay.hide();
        Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => MysteryOrderDetailScreen(
                  order: applicant.order,
                  isPublisher: true,
                  deal: deal,
                  actions: [
                    CustomDealButton(
                      text: L10n.of(context)!.confirmAccept,
                      onPressed: () => _showAssignConfirm(applicant),
                      color: AppColor.primary,
                      isOutlined: false,
                      fontSize: 15,
                      height: 50,
                    )
                  ],
                )));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: (){
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_)=>PartnerDetailsScreen(partner: applicant.partner))
                );
              },
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 头部：用户与时间
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, size: 20, color: AppColor.primary),
                          const SizedBox(width: 8),
                          Text(applicant.partner.username, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        ],
                      ),
                      Text(
                        timeAgoDisplay(DateTime.fromMillisecondsSinceEpoch(applicant.partner.applyTimestamp! * 1000)),
                        style: TextStyle(color: AppColor.paragraph, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // 评价分
                  Row(
                    children: [
                      _buildScoreItem(L10n.of(context)!.good, countEstimate(applicant.partner.scores?['accept']['good'])),
                      const SizedBox(width: 12),
                      _buildScoreItem(L10n.of(context)!.mid, countEstimate(applicant.partner.scores?['accept']['mid'])),
                      const SizedBox(width: 12),
                      _buildScoreItem(L10n.of(context)!.bad, countEstimate(applicant.partner.scores?['accept']['bad'])),
                    ],
                  ),
                  const Divider(height: 30),
                  // 核心参数
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildDataVerticalItem(L10n.of(context)!.servicePeoples, L10n.of(context)!.personUnit(applicant.order.applicantCount)),
                      _buildDataVerticalItem(L10n.of(context)!.serviceDuration, L10n.of(context)!.hourUnit(applicant.order.applicantTime)),
                      _buildDataVerticalItem(L10n.of(context)!.price,
                          formatPrice2(price: applicant.order.price,),
                      color: AppColor.secondary),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (applicant.order.applicantContent != null)
              _buildLongTextItem(L10n.of(context)!.content, applicant.order.applicantContent!),
            if (applicant.order.applicantRequire != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: _buildLongTextItem(L10n.of(context)!.require, applicant.order.applicantRequire!),
              ),
            const SizedBox(height: 16),
            // 操作按钮
            // _buildAcceptButton(applicant),
          ],
        ),
      ),
    );
  }

  Widget _buildMysteryApplicantCard(MysteryApplicant applicant){
    return GestureDetector(
      onTap: () async {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => PartnerDetailsScreen(partner: applicant.partner)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.person, size: 20, color: AppColor.primary),
                    const SizedBox(width: 8),
                    Text(
                      applicant.partner.username,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ],
                ),
                Text(
                  timeAgoDisplay(DateTime.fromMillisecondsSinceEpoch(applicant.partner.applyTimestamp! * 1000)),
                  style: TextStyle(color: AppColor.paragraph, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 左侧区域：评价 + 申请内容摘要
                    Wrap(
                      spacing: 12,
                      children: [
                        _buildScoreItem(L10n.of(context)!.good, countEstimate(applicant.partner.scores?['accept']['good'])),
                        _buildScoreItem(L10n.of(context)!.mid, countEstimate(applicant.partner.scores?['accept']['mid'])),
                        _buildScoreItem(L10n.of(context)!.bad, countEstimate(applicant.partner.scores?['accept']['bad'])),
                      ],
                    ),
                    Text(
                      formatPrice2(price: applicant.order.price),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColor.secondary, // 盲盒价格通常使用强调色
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 10,),
                CustomDealButton(
                  text: L10n.of(context)!.confirmAccept,
                  onPressed: () => _showAssignConfirm(applicant),
                  color: AppColor.secondary,
                  isOutlined: false,
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  // 3. 统计汇总行
  Widget _buildSummaryBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(L10n.of(context)!.totalApplication(applicantListLength), style: const TextStyle(fontWeight: FontWeight.w600)),
          PopupMenuButton<SortOption>(
            onSelected: _handleSortChange, // 触发后端重新抓取
            initialValue: _currentSort,
            itemBuilder: (context) => [
              PopupMenuItem(
                  value: SortOption.priceDesc, child: Text(L10n.of(context)!.priceDesc)),
              PopupMenuItem(
                  value: SortOption.priceASC, child: Text(L10n.of(context)!.priceAsc)),
              if (!widget.deal.isMystery)
                PopupMenuItem(
                    value: SortOption.durationDesc, child: Text(L10n.of(context)!.durationDesc)),
              if (!widget.deal.isMystery)
                PopupMenuItem(
                    value: SortOption.durationASC, child: Text(L10n.of(context)!.durationAsc)),
            ],
            child: Row(
              children: [
                Text(_currentSort?.localizedName() ?? L10n.of(context)!.sorting, style: TextStyle(color: AppColor.paragraph, fontSize: 13)),
                Icon(Icons.swap_vert, size: 18, color: AppColor.paragraph),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSortChange(SortOption newSort) async {
    if (_currentSort == newSort) return;

    setState(() {
      _currentSort = newSort;
      _page = 1;
      _applicants.clear();
    });

    context.loaderOverlay.show();
    await _fetch();
    if (mounted) context.loaderOverlay.hide();

    _refreshController.refreshCompleted(resetFooterState: true);
  }

  void _showAssignConfirm(MysteryApplicant applicant) {
    if (applicant.partner.applyStatus == ApplyStatus.applying) {
      // GetIt.instance.get<Logger>().d('click');
      showConfirmDialog(context: context, title:  L10n.of(context)!.acceptCooperation, msg:  L10n.of(context)!.confirmCooperation, onConfirm: ()async{
        final res = await MysteryOrderApi.acceptById(applicant.order.id);
        if(mounted){
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>PostMysteryScreen(tabIndex: 2)));
        }
      });
    }
  }
}
