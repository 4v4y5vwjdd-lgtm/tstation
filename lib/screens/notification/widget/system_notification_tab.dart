import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../exceptions/no_internet_exception.dart';
import '../../../models/refund_detail.dart';
import '../../../models/system_notification.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../models/user_verify_data.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/notification_click_handler.dart';
import '../../../utils/package.dart';
import '../../../widgets/screen/refund_failed_screen.dart';
import '../../user_profile/transaction_record/user_verify_screen.dart';
import '../../user_profile/transaction_record/verify_confirm_screen.dart';
import 'notification_layout.dart';


class SystemNotificationTab extends StatefulWidget{
  final Function(int?)? onRead;
  const SystemNotificationTab({
    super.key,
    this.onRead,
  });
  @override
  State<StatefulWidget> createState() => SystemNotificationTabState();

}
class SystemNotificationTabState extends State<SystemNotificationTab> with AutomaticKeepAliveClientMixin {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false; // to avoid duplicate attemps at fetching from api

  int _page = 1;
  final List<SystemNotification> _notifs = [];
  PaginatedData<List<SystemNotification>>? _response;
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
    PaginatedData<List<SystemNotification>>? response;
    try {
      response = await SystemNotification.fetch(page: _page);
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
  bool _initialized = false;
  void initIfNeeded() {
    if (_initialized) return;
    _initialized = true;
    _refreshController.requestRefresh();
  }
  @override
  void initState() {
   /* WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _search();
    });*/

    super.initState();
  }
  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: SingleChildScrollView(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.9 - 60,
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

                return NotificationLayout(title: notification.title,
                    subtitle: notification.notice,
                    time: timeAgoDisplay(notification.createdAt),
                    unread: notification.readAt == null,
                    onTap: ()async{await _handleSystemNotification(context, notification);});
              },
            ),
          ),
        ),
      ),
    );
  }
  Future<void> _handleSystemNotification(BuildContext context, SystemNotification notification)async{
    /*final type = notification.notifiableType;
    if( type== NOTIFIABLE_TYPE_USER_VERIFY){
      context.loaderOverlay.show();
      final model = await  UserVerifyData.fetchVerifyById(id: notification.notifiableId!);
      if(model == null || !context.mounted){
        if(context.mounted)context.loaderOverlay.hide();
        return;
      }
      context.loaderOverlay.hide();
      Navigator.of(context).push(MaterialPageRoute(builder: (_)=>VerifyConfirmScreen(model: model, errorMessage: notification.notice,
      returnEdit: (){
        pushPage(UserVerifyScreen());
      },
      )));
    }else if(type == NOTIFIABLE_TYPE_REFUND){
      context.loaderOverlay.show();
      final refundDetail = await RefundDetail.getDetail(refundId: notification.notifiableId!);
      if(refundDetail == null || !context.mounted){
        if(context.mounted)context.loaderOverlay.hide();
        return;
      }
      context.loaderOverlay.hide();
      Navigator.of(context).push(MaterialPageRoute(builder: (_)=>RefundFailedScreen(refundDetail: refundDetail,notification: notification ,userId: user.id!)));
    }else if(type == NOTIFIABLE_TYPE_DEAL_REPORT){
      NotificationClickHandler().handleSystemClick(systemNotification: notification);
    }*/
    NotificationClickHandler().handleSystemClick(systemNotification: notification);
    /// To pass the updated number of notifications to bottom nav and app bar
    widget.onRead?.call(
      await SystemNotification.read(id: notification.id)
    );
    notification.readAt = DateTime.now();
    setState(() {});
  }
  Future<void> pushPage(Widget page)async{
     Navigator.of(context).push(MaterialPageRoute(builder: (_)=>page));
}

  @override
  bool get wantKeepAlive =>true;
}