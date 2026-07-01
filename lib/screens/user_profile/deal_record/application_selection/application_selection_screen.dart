import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../../enums/apply_status.dart';
import '../../../../enums/network_status.dart';
import '../../../../enums/order_type.dart';
import '../../../../exceptions/no_internet_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/chat_conversation.dart';
import '../../../../models/order.dart';
import '../../../../models/paginated_data.dart';
import '../../../../models/partner.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/network.dart';
import '../../../../utils/package.dart';
import '../../../../utils/security_guard.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/composes/dialog/membership_fee_dialog.dart';
import '../../../../widgets/deal/applicant_requirements.dart';
import '../../../../widgets/layout_box.dart';
import '../../../../widgets/network_aware.dart';
import '../../../../widgets/screen/order_chat_screen.dart';
import '../../../authentication/authentication_screen.dart';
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
  int? _acceptLoadingIndex;
  late int applicantListLength = widget.order.applicantsId?.length ?? 0;
  late Order _order = widget.order;

  PaginatedData<List<Partner>>? _response;

  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;
  ApplicantRequirementFilter _requirementFilter = ApplicantRequirementFilter.all;

  List<Partner> get _filteredApplicants {
    final requirements = ApplicantRequirementsData.fromOrder(_order);
    return _applicants
        .where((applicant) => requirements.passesRequirementFilter(
      _requirementFilter,
      genderId: applicant.title.id,
      dob: applicant.dob,
    ))
        .toList();
  }

  Widget _buildRequirementFilterMenu() {
    final l10n = L10n.of(context)!;
    return PopupMenuButton<ApplicantRequirementFilter>(
      onSelected: (value) {
        if (_requirementFilter == value) return;
        setState(() => _requirementFilter = value);
      },
      initialValue: _requirementFilter,
      itemBuilder: (context) => [
        PopupMenuItem(
          value: ApplicantRequirementFilter.all,
          child: Text(l10n.all),
        ),
        PopupMenuItem(
          value: ApplicantRequirementFilter.meets,
          child: Text(l10n.applicantRequirementsMet),
        ),
        PopupMenuItem(
          value: ApplicantRequirementFilter.notMeets,
          child: Text(l10n.applicantRequirementsNotMet),
        ),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _requirementFilter.localizedName(l10n),
            style: TextStyle(color: AppColor.paragraph, fontSize: 13),
          ),
          Icon(Icons.filter_list, size: 18, color: AppColor.paragraph),
        ],
      ),
    );
  }

  Future<void> _fetch({bool initial = false}) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Partner>>? response;
    try {
      if (initial) {
        Order? refreshedOrder;
        await Future.wait<void>([
          Order.getDealById(
            ids: widget.order.id,
            context: context,
          ).then((deal) {
            if (deal is Order) refreshedOrder = deal;
          }),
          Order.fetchApplicantsData(
            id: widget.order.id,
            page: _page,
          ).then((value) => response = value),
        ]);
        if (!mounted) {
          _isFetching = false;
          return;
        }
        _response = response;
        if (_response != null) _applicants.addAll(_response!.data);
        setState(() {
          if (refreshedOrder != null) _order = refreshedOrder!;
          _page++;
          _isFetching = false;
        });
      } else {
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
      }
      if (_response == null) return;
      if (!_response!.hasNextPage()) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      if (mounted) setState(() => _isFetching = false);
    } catch (e) {
      if (mounted) {
        setState(() => _isFetching = false);
        AppToast.warn(L10n.of(context)!.noResult);
      }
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
      await _fetch(initial: true);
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
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: LayoutBox(
                title: L10n.of(context)!.dealDetail,
                child: DealRecord(
                  order: _order,
                  disableDate: true,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: LayoutBox(
                  fillRemaining: true,
                  title: L10n.of(context)!.totalApplication(applicantListLength),
                  titleTrailing: _buildRequirementFilterMenu(),
                  child: StreamProvider<NetworkStatus>(
                    create: (context) => NetworkStatusService.instance.networkStream,
                    initialData: NetworkStatus.online,
                    child: NetworkAware(
                      onlineChild: ptr.SmartRefresher(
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
                            : _filteredApplicants.isEmpty
                            ? Center(
                          child: Text(
                            L10n.of(context)!.noApplicants,
                            style: TextStyle(
                              color: AppColor.paragraph,
                              fontSize: 14,
                            ),
                          ),
                        )
                            : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                          itemCount: _filteredApplicants.length,
                          itemBuilder: (context, index) {

                            final applicant = _filteredApplicants[index];
                            final l10n = L10n.of(context)!;
                            final requirements =
                            ApplicantRequirementsData.fromOrder(_order);
                            final mismatchLabel = requirements
                                .publisherMismatchLabel(
                              l10n,
                              genderId: applicant.title.id,
                              dob: applicant.dob,
                            );

                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  /// 左边按钮区域（固定宽度）
                                  SizedBox(

                                    child: Row(
                                      mainAxisSize:MainAxisSize.min,
                                      children: [
                                        /// Accept
                                        ElevatedButton(
                                          onPressed: applicant.applyStatus != ApplyStatus.applying
                                              ? null
                                              : (_acceptLoadingIndex != null
                                              ? null
                                              : () async {

                                            setState(() {
                                              _acceptLoadingIndex = index;
                                            });

                                            try {

                                              final order = await Order.getDealById(
                                                ids: widget.order.id,
                                                context: context,
                                              ) as Order;

                                              if (!context.mounted) return;

                                              if (order.statusId == 14 &&
                                                  order.acceptStatusId == 21) {

                                                setState(() {
                                                  _acceptLoadingIndex = null;
                                                });

                                                genericDialog(
                                                  context: context,
                                                  title: L10n.of(context)!.failedDeal2,
                                                  msg: L10n.of(context)!.hadAccept,
                                                );

                                                return;
                                              }

                                              final user = getIt.get<User>();
                                              if(!user.isMembership){
                                                await MembershipFeeDialog.show(context);
                                                return;
                                              }

                                              await Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      AcceptApplicationScreen(
                                                        order: widget.order,
                                                        partner: applicant,
                                                      ),
                                                ),
                                              );

                                            } catch (_) {

                                            } finally {

                                              if (context.mounted) {
                                                setState(() {
                                                  _acceptLoadingIndex = null;
                                                });
                                              }
                                            }
                                          }),
                                          style: ElevatedButton.styleFrom(
                                            elevation: 0,
                                            backgroundColor:
                                            applicant.applyStatus == ApplyStatus.applying
                                                ? AppColor.secondary
                                                : AppColor.paragraph.withOpacity(0.3),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(60, 30),
                                          ),
                                          child: _acceptLoadingIndex == index &&
                                              applicant.applyStatus ==
                                                  ApplyStatus.applying
                                              ? const SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white,
                                            ),
                                          )
                                              : Text(
                                            applicant.applyStatus ==
                                                ApplyStatus.applying
                                                ? L10n.of(context)!.accept
                                                : L10n.of(context)!.cancelled,
                                            style: TextStyle(
                                              color: applicant.applyStatus ==
                                                  ApplyStatus.applying
                                                  ? Colors.white
                                                  : AppColor.paragraph,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 8,),
                                        /// Contact
                                        ElevatedButton(
                                          onPressed: () async {

                                            final order = widget.order;

                                            context.loaderOverlay.show();

                                            try {

                                              final conversation =
                                              await ChatConversation
                                                  .getChatConversation(
                                                ownerId: order.owner!.id,
                                                applicantId:
                                                applicant.id,
                                                dealId: order.id,
                                                type: OrderType.deal.name,
                                              );

                                              if (!context.mounted) return;

                                              context.loaderOverlay.hide();

                                              SecurityGuard.push(
                                                context,
                                                MaterialPageRoute(
                                                  builder: (_) => OrderChatScreen(
                                                    conversationUuid:
                                                    conversation?.uuid,
                                                    type: OrderType.deal,
                                                    dealId: order.id,
                                                    partner:
                                                    applicant,
                                                    isOwner: true,
                                                  ),
                                                ),
                                              );

                                            } finally {

                                              if (context.mounted) {
                                                context.loaderOverlay.hide();
                                              }
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            elevation: 0,
                                            backgroundColor:
                                            AppColor.primary,
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                            padding: EdgeInsets.zero,
                                            minimumSize: const Size(60, 30),
                                          ),
                                          child: Text(
                                            L10n.of(context)!.contact2,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 12),

                                  /// 右边内容区域
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {

                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                PartnerDetailsScreen(
                                                  partner: applicant,
                                                ),
                                          ),
                                        );
                                      },
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [

                                          /// 用户信息
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                              children: [

                                                /// 用户名
                                                Row(
                                                  children: [

                                                    Icon(
                                                      Icons.person,
                                                      size: 18,
                                                      color: AppColor.primary,
                                                    ),

                                                    const SizedBox(width: 4),

                                                    Expanded(
                                                      child: Text(
                                                        applicant.username,
                                                        style: TextStyle(
                                                          color: AppColor.primary,
                                                          fontSize: 13,
                                                        ),
                                                        maxLines: 1,
                                                        overflow:
                                                        TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                  ],
                                                ),

                                                if (mismatchLabel != null) ...[
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    mismatchLabel,
                                                    style: TextStyle(
                                                      color: AppColor.error,
                                                      fontSize: 11,
                                                    ),
                                                  ),
                                                ],

                                                /*const SizedBox(height: 5),

                                                /// 分数
                                                if (applicant.applyStatus ==
                                                    ApplyStatus.applying)
                                                  Wrap(
                                                    spacing: 10,
                                                    runSpacing: 4,
                                                    children: [

                                                      Text.rich(
                                                        TextSpan(
                                                          children: [

                                                            TextSpan(
                                                              text:
                                                              L10n.of(context)!
                                                                  .good,
                                                              style: TextStyle(
                                                                color: AppColor
                                                                    .paragraph,
                                                              ),
                                                            ),

                                                            const WidgetSpan(
                                                              child:
                                                              SizedBox(width: 2),
                                                            ),

                                                            TextSpan(
                                                              text: countEstimate(
                                                                applicant.scores?[
                                                                'accept']
                                                                ['good'],
                                                              ),
                                                              style: TextStyle(
                                                                color:
                                                                AppColor.primary,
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
                                                              text:
                                                              L10n.of(context)!
                                                                  .mid,
                                                              style: TextStyle(
                                                                color: AppColor
                                                                    .paragraph,
                                                              ),
                                                            ),

                                                            const WidgetSpan(
                                                              child:
                                                              SizedBox(width: 2),
                                                            ),

                                                            TextSpan(
                                                              text: countEstimate(
                                                                applicant.scores?[
                                                                'accept']
                                                                ['mid'],
                                                              ),
                                                              style: TextStyle(
                                                                color:
                                                                AppColor.primary,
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
                                                              text:
                                                              L10n.of(context)!
                                                                  .bad,
                                                              style: TextStyle(
                                                                color: AppColor
                                                                    .paragraph,
                                                              ),
                                                            ),

                                                            const WidgetSpan(
                                                              child:
                                                              SizedBox(width: 2),
                                                            ),

                                                            TextSpan(
                                                              text: countEstimate(
                                                                applicant.scores?[
                                                                'accept']
                                                                ['bad'],
                                                              ),
                                                              style: TextStyle(
                                                                color:
                                                                AppColor.primary,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),*/
                                              ],
                                            ),
                                          ),

                                          const SizedBox(width: 10),

                                          /// 时间区域
                                          SizedBox(
                                            width: 55,
                                            child: Column(
                                              children: [

                                                Text(
                                                  timeAgoDisplay(
                                                    DateTime
                                                        .fromMillisecondsSinceEpoch(
                                                      applicant.applyTimestamp! *
                                                          1000,
                                                    ),
                                                  ),
                                                  style: TextStyle(
                                                    color: AppColor.paragraph,
                                                    fontSize: 10,
                                                  ),
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  textAlign: TextAlign.center,
                                                ),

                                                const SizedBox(height: 5),

                                                Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: 15,
                                                  color: AppColor.paragraph,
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
                            );
                          },
                        ),
                      ),
                      offlineChild: Container(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
