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
import '../../../../utils/network.dart';
import '../../../../utils/package.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/layout_box.dart';
import '../../../../widgets/network_aware.dart';
import '../../../enums/order_type.dart';
import '../../../enums/sort_options.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/mystery_applicant.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../utils/dialog.dart';
import '../../../utils/security_guard.dart';
import '../../../widgets/composes/dialog/membership_fee_dialog.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/mystery_applicant_card.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../authentication/authentication_screen.dart';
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
  ExecutionType? _currentExecutionType;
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
            option: _currentSort,
            type: _currentExecutionType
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
            title: L10n.of(context)!.dealDetail,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
              child: SizedBox(
                width: double.infinity,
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
          ),
          const SizedBox(
            height: 10,
          ),
          if (widget.deal.isMystery)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 2),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  L10n.of(context)!.mysterySelectPartnerPrivacyBanner,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.4,
                    color: Colors.blue.shade900,
                  ),
                ),
              ),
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
                      final applicant = _applicants[index];
                      if(widget.deal.isMystery){
                        return MysteryApplicantCard(
                          applicant: applicant,
                          isMystery: true,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => PartnerDetailsScreen(
                                  partner: applicant.partner,
                                ),
                              ),
                            );
                          },

                          actions: [
                            CustomDealButton(
                              text: L10n.of(context)!.contact2,
                              onPressed: () => onContact(applicant),
                              color: AppColor.primary,
                              isOutlined: false,
                            ),

                            CustomDealButton(
                              text: L10n.of(context)!.confirmAccept,
                              onPressed: ()async => _showAssignConfirm(applicant),
                              color: AppColor.secondary,
                              isOutlined: false,
                            ),

                          ],
                        );
                      }
                      return MysteryApplicantCard(applicant: applicant, onTap: ()async=>onDetailTap(context, applicant),onContact: ()async=>onContact(applicant),
                      actions: [
                        CustomDealButton(
                          text: L10n.of(context)!.contact2,
                          onPressed: () => onContact(applicant),
                          color: AppColor.primary,
                          isOutlined: false,
                        ),
                        CustomDealButton(
                          text: L10n.of(context)!.details,
                          onPressed: ()async => onDetailTap(context, applicant),
                          color: AppColor.secondary,
                          isOutlined: false,
                        ),
                      ],);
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
  // 3. 统计汇总行
  Widget _buildSummaryBar() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        widget.deal.isMystery ? 4 : 10,
        16,
        10,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(L10n.of(context)!.totalApplication(applicantListLength), style: const TextStyle(fontWeight: FontWeight.w600)),
          Row(children: [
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
            SizedBox(width: 10,),
            PopupMenuButton<ExecutionType>(
              onSelected: _handleExecutionTypeChange, // 你需要定义这个回调
              initialValue: _currentExecutionType,     // 你需要定义这个变量
              itemBuilder: (context) => [
                PopupMenuItem(value: ExecutionType.all, child: Text(L10n.of(context)!.all)),
                PopupMenuItem(value: ExecutionType.noLimit, child: Text(L10n.of(context)!.noLimit2)),
                PopupMenuItem(value: ExecutionType.online, child: Text(L10n.of(context)!.online)),
                PopupMenuItem(value: ExecutionType.offline, child: Text(L10n.of(context)!.offline)),
              ],
              child: Row(
                children: [
                  Text(_currentExecutionType?.localizedName() ?? L10n.of(context)!.form, style: TextStyle(color: AppColor.paragraph, fontSize: 13)),
                  Icon(Icons.filter_list, size: 18, color: AppColor.paragraph),
                ],
              ),
            ),
          ],)
        ],
      ),
    );
  }
  Future<void> _handleExecutionTypeChange(ExecutionType newType) async {
    if (_currentExecutionType == newType) return;

    setState(() {
      _currentExecutionType = newType;
      _page = 1;
      _applicants.clear();
    });

    context.loaderOverlay.show();
    await _fetch();
    if (mounted) context.loaderOverlay.hide();

    _refreshController.refreshCompleted(resetFooterState: true);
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

  void _showAssignConfirm(MysteryApplicant applicant) async{
    if (applicant.partner.applyStatus == ApplyStatus.applying) {
      // GetIt.instance.get<Logger>().d('click');
      final user = getIt.get<User>();
      if(!user.isMembership){
        await MembershipFeeDialog.show(context);
        return;
      }
      showConfirmDialog(context: context, title:  L10n.of(context)!.acceptCooperation, msg:  L10n.of(context)!.confirmCooperation, onConfirm: ()async{
        await MysteryOrderApi.acceptById(applicant.order.id);
        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (_) => PostMysteryScreen(tabIndex: 2),
            ),
                (route) => route.isFirst,
          );
        }
      });
    }
  }

  Future<void> onContact(MysteryApplicant applicant) async{
    final partner = applicant.partner;
    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: widget.deal.owner!.id,
        applicantId: partner.id,
        dealId:widget.deal.id,
        type: OrderType.mystery.name);
    if (mounted) {
      context.loaderOverlay.hide();
      SecurityGuard.push(context, MaterialPageRoute(
          builder: (_) => OrderChatScreen(
            conversationUuid: conversation?.uuid,
            type: OrderType.mystery,
            dealId: widget.deal.id,
            partner: partner,
            isOwner: true,
          )));
    }
  }
  
  Future<void> onDetailTap(BuildContext context, MysteryApplicant applicant)async{
    context.loaderOverlay.show();
    final deal = await MysteryApi.getDealById(id: applicant.order.mysteryId);
    if(!context.mounted)return;
    context.loaderOverlay.hide();
    final refreshed = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => MysteryOrderDetailScreen(
          order: applicant.order,
          isPublisher: true,
          deal: deal,
          actions: [
            CustomDealButton(
              text: L10n.of(context)!.contact,
              onPressed: () => onContact(applicant),
              color: AppColor.primary,
              isOutlined: true,
              fontSize: 15,
              height: 50,
            ),
            CustomDealButton(
              text: L10n.of(context)!.confirmAccept,
              onPressed: () async=> _showAssignConfirm(applicant),
              color: AppColor.secondary,
              isOutlined: false,
              fontSize: 15,
              height: 50,
            )
          ],
        ),
      ),
    );
    if (mounted && refreshed == true) {
      await _refresh();
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}
