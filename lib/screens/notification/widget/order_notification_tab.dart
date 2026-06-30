import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../enums/verify_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/deal_notification.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/order_route_helper.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../authentication/authentication_screen.dart';
import '../../jury/jury_dispute_entry.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../user_profile/deal_record/do_mystery_screen.dart';
import '../../user_profile/deal_record/review_screen.dart';
import '../../user_profile/deal_record/static_records/closed_deal_screen.dart';
import '../../user_profile/mystery_deal_record/cancelled_mystery_screen.dart';
import '../../user_profile/user_inactive_screen.dart';
import 'notification_layout.dart';

class OrderNotificationTab extends StatefulWidget{
  final Function(int?)? onRead;
  const OrderNotificationTab({
    super.key,
    this.onRead,
  });
  @override
  State<StatefulWidget> createState() => OrderNotificationTabState();

}
class OrderNotificationTabState extends State<OrderNotificationTab> with AutomaticKeepAliveClientMixin{
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false; // to avoid duplicate attemps at fetching from api
  bool _isHandlingNotification = false;
  int _page = 1;
  final List<DealNotification> _notifs = [];
  PaginatedData<List<DealNotification>>? _response;
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;
  final User user = GetIt.instance.get<User>();
  Future<void> _refresh() async {
    setState(() {
      _notifs.clear();
      _isFetching = false;
      _page = 1;
    });
    await _search();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  Future<void> _search() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<DealNotification>>? response;
    try {
      response = await DealNotification.fetch(page: _page);
      _response = response;
      if (_response != null) _notifs.addAll(_response!.data);
      // Refresh notification count by calling setState in DealAppLayout's state
      widget.onRead?.call(null);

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
    } catch (e) {
      getIt.get<Logger>().e(e);
      if (!mounted) return;
      // AppToast.warn(L10n.of(context)!.noResult);
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }
  void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }
  int _lastCount = 0;
  @override
  void initState() {
    _lastCount = Global.unreadCountsNotifier.value.order;
    super.initState();
  }
  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  bool _init = false;
  void initIfNeeded() {
    if (!mounted) return;
    int currentCount = Global.unreadCountsNotifier.value.order;
    if (currentCount > _lastCount ||!_init) {
      _lastCount = currentCount;
      _init = true;
      _refreshController.requestRefresh();
    } else {
      _lastCount = currentCount;
    }
  }
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _refresh,
        onLoading: _search,
        footer: customFooter(
          hide: !canScroll,
        ),
        child: _isFetching
            ? Container()
            : ListView.builder(
          padding: const EdgeInsets.only(top: 5),
          controller: _scrollController,
          itemCount: _notifs.length,
          itemBuilder: (context, index) {
            final notification = _notifs[index];
            if(!notification.mystery){
              if(notification.order == null) {
                return NotificationLayout(
                    title:  notification.text.get(AppLocalization.currentLocale!),
                    subtitle: null,
                    time: timeAgoDisplay(notification.createdAt), unread: notification.readAt == null, imageUrl:null, onTap: ()async{await handleDeal(notification, user);});
              }else{
                final order = notification.order as Order;
                final bool hasImage = order.thumbUrls.isNotEmpty;
                return NotificationLayout(
                    title:  notification.text.get(AppLocalization.currentLocale!),
                    subtitle: order.title,
                    time: timeAgoDisplay(notification.createdAt), unread: notification.readAt == null,
                    imageUrl:  hasImage ? (order.thumbUrls.isEmpty
                    ? order.imageUrls[0].toString()
                    : order.thumbUrls[0].toString())
                    : null,
                    onTap: ()async{await handleDeal(notification, user);});
              }
            }else{
              final order = notification.order as MysteryOrder;
              final bool hasImage = order.thumbUrls.isNotEmpty;
              return NotificationLayout(
                  title:  notification.text.get(AppLocalization.currentLocale!),
                  subtitle: order.mysteryTitle,
                  time: timeAgoDisplay(notification.createdAt), unread: notification.readAt == null,
                  imageUrl:  hasImage
                  ? (order.thumbUrls.isEmpty
                  ? order.imageUrls[0].toString()
                  : order.thumbUrls[0].toString())
                  : null, onTap: ()async{await handleMystery( notification);});
            }
          },
        ),
      ),
    );
  }
  void _pushPage(Widget page){
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }
  Future<void> handleMystery(DealNotification notification) async {
    if(_isHandlingNotification)return;
    _isHandlingNotification = true;
    final noticeId = notification.noticeId;
    final order = notification.order as MysteryOrder;

    switch(noticeId){
      case 7:
      case 8:
      // 接单者取消任务
        context.loaderOverlay.show();
        final res = await Future.wait([
          MysteryPayment.fetchPaymentDetails(orderId: order!.id),
          Cancellation.fetchByOrderId(orderId: order.id)
        ]);
        final payment = res[0] as MysteryPayment;
        final cancellation = res[1] as Cancellation;
        if(!mounted)break;
        context.loaderOverlay.hide();
        _pushPage(CancelledMysteryScreen(
            order: order,
            payment: payment,
            cancellation: cancellation,
            userId: user.id!));
        // CancelledMysteryScreen()
        // 发单者取消任务
        break;
      case 9:
      case 13:
        context.loaderOverlay.show();
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 0),
          ),
              (route) => false,
        );
        context.loaderOverlay.hide();
        break;
    //未完成待回应
      case 10:
      case 12:
        context.loaderOverlay.show();
        final res = await Future.wait([
          MysteryDebateApi.getDebate(orderId: order!.id),
          MysteryApi.getDealById(id: order.mysteryId),
          MysteryPayment.fetchPaymentDetails(orderId: order.id)
        ]);

        final notCompleted = res[0] as MysteryNotComplete;
        final deal = res[1] as MysteryDeal;
        final payment = res[2] as MysteryPayment?;
        if (payment == null) break;
        final isOwner = order.owner!.id == user.id;
        final replyPage = await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
          order: order,
          partner: isOwner ? order.applicant! : order.owner!,
          notCompleted: notCompleted,
          isOwner: isOwner,
          deal: deal,
          payment: payment,
        );
        if(!mounted)break;
        context.loaderOverlay.hide();
        _pushPage(replyPage);
        break;

      case 16:
        break;
      default:
        await OrderRouteHelper.navigatorByStatus(orderId: order.id);
        break;
    }
    if(!mounted)return;
    context.loaderOverlay.hide();
    widget.onRead?.call(
      order != null
          ? await DealNotification.read(
          dealId: notification.order!.id,
          noticeId: notification.noticeId,
          mystery: true
      )
          : await DealNotification.read(
          id: notification.id,
          mystery: true
      ),
    );

    notification.readAt = DateTime.now();

    setState(() {
      _isHandlingNotification = false;
    });
  }

  Future<void> handleDeal(DealNotification notification, User user) async{

    context.loaderOverlay.show();
    final newNotification = await DealNotification.getNotification(noticeId: notification.id);
    if(newNotification == null || !mounted) return;
    context.loaderOverlay.hide();

    if(_isHandlingNotification)return;

    _isHandlingNotification = true;
    final order = newNotification.order as Order?;
    // TODO update to identify with noticeId instead, current logic is difficult to read
    if (!(newNotification.noticeId == 9 || newNotification.noticeId == 13)) {
      if (newNotification.order != null) {

        context.loaderOverlay.show();
        // check for unpublished review
        Review? review = await Order.getReview(recipientId: user.id!, dealId: order!.id);
        if ((order.acceptStatusId == 29 || order.statusId == 18) && !(review?.published ?? true)) {
          Partner doer = order!.finalApplicant!;
          Partner dealer = order!.owner!;
          bool isOwner = user.id == dealer.id;
          if (!context.mounted) return;
          context.loaderOverlay.hide();
          genericDialog(
            context: context,
            title: L10n.of(context)!.reviewFirst,
            msg: L10n.of(context)!.checkAfterReview,
            buttonText: L10n.of(context)!.goToReview,
            onDismissed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ReviewScreen(
                    order: order!,
                    partner: isOwner ? doer : dealer,
                    payment: order!.payment,
                    isOwner: isOwner,
                  ),
                ),
              );
            },
          );
        } else {
          // non-review case
          if (newNotification.noticeId == 6 && !applied(order.applicantsId, user.id)) {
            AppToast.alert(L10n.of(context)!.canceledApply);
          }
          if (!context.mounted) return;
          if (order.verify == VerifyStatus.warning || order.verify == VerifyStatus.checking) {
            await Order.getDeclinedDetails(id: order.id).then((details) {
              context.loaderOverlay.hide();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ClosedDealScreen(
                    order: order!,
                    declinedDetails: details,
                  ),
                ),
              );
            });
          } else {
            Widget page = await pagePresetByStatus(
              order: order,
              user: user,
              cancelId: newNotification.cancelId,
              context: context,
            );
            if (!context.mounted) return;
            context.loaderOverlay.hide();
            if (page is! Container) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => page,
                ),
              );
            }
          }
        }
      } else {
        // User status case
        context.loaderOverlay.show();
        Map<String, dynamic> resData = await user.fetchDeclinedDetails();
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserInactiveScreen(
              details: resData['declined'],
            ),
          ),
        );
        context.loaderOverlay.hide();
      }
    } else {
      // Go to homepage case
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const DealAppLayout(index: 0),
        ),
            (route) => false,
      );
    }

    /// To pass the updated number of notifications to bottom nav and app bar
    widget.onRead?.call(
      order != null
          ? await DealNotification.read(
        dealId: order!.id,
        noticeId: newNotification.noticeId,
      )
          : await DealNotification.read(
        id: newNotification.id,
      ),
    );
    _isHandlingNotification = false;
    notification.readAt = DateTime.now();
    if(mounted){
      context.loaderOverlay.hide();
      setState(() {});
      debugPrint('Notification ${notification.id} marked as read');
    }
  }

  @override
  bool get wantKeepAlive => true;
}