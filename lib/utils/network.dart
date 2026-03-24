import 'dart:async';

import 'package:flutter/material.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../enums/network_status.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/mystery_deal.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/order/apis/mystery_api.dart';
import '../screens/order/apis/mystery_favorites_api.dart';
import '../screens/user_profile/deal_record/partner_details_screen.dart';
import '../services/api.dart';
import '../styles/color.dart';
import '../widgets/screen/view_mystery_screen.dart';
import '../widgets/screen/view_order_screen.dart';

import 'deal.dart';
import 'dialog.dart';
import 'misc.dart';
import 'payment_manager.dart';
import 'toast.dart';

GetIt _getIt = GetIt.instance;

/// Checks continuously whether the device is connected to the internet
class NetworkStatusService {
  NetworkStatusService._internal();
  static final NetworkStatusService _instance = NetworkStatusService._internal();
  static NetworkStatusService get instance => _instance;

  Connectivity connectivity = Connectivity();
  StreamController<NetworkStatus> controller = StreamController.broadcast();
  Stream<NetworkStatus> get networkStream => controller.stream;

  void initialize() async {
    List<ConnectivityResult> result = await connectivity.checkConnectivity();
    _checkStatus(result);
    connectivity.onConnectivityChanged.listen((result) {
      _checkStatus(result);
    });
  }

  void _checkStatus(List<ConnectivityResult> result) async {
    NetworkStatus isOnline = NetworkStatus.online;
    if (result.contains(ConnectivityResult.none)) {
      isOnline = NetworkStatus.offline;
    } else {
      isOnline = NetworkStatus.online;
    }
    controller.sink.add(isOnline);
  }

  void disposeStream() => controller.close();
}

/// Builds a URI on top of `APP_HOST` (server URL)
///
/// In other words, "`schema`://`host`/..." will be automatically filled in.
Uri buildAppUri({
  String? path,
  Map<String, dynamic>? queryParameters,
  String? fragment,
}) {
  return Uri(
    scheme: 'https',
    host: AppConnectivity.appHost,
    path: path,
    queryParameters: queryParameters,
    fragment: fragment,
  );
}

/// Deep Linking
void handleDeepLink(Uri deepLink) async {
  final scheme = deepLink.scheme;
  final res = await Api().get(path: 'api/settings/key', queries: {'key': 'share_url'});
  final share_host = res?.data!['data'];
  if(scheme=='https' && deepLink.host==share_host){

    //String aaa = "jbjalipaymini://backfromalipay?errCode=1000&errStr=%E7%94%A8%E6%88%B7%E5%8F%96%E6%B6%88%E6%94%AF%E4%BB%98";
    //Uri deepLinksss = Uri.parse(aaa);

    // Get all query parameters
    /*Map<String, String> queryParams = deepLink.queryParameters;

    List<int> codeArray = [1000, 1001, 1002, 1003, 2001, 2002, 2003];
    int errCode = int.parse(queryParams['errCode']!);
    if (codeArray.contains(errCode)) {
      String? errStr = queryParams['errStr'];
      if (errStr != null) {
        AppToast.success(errStr);
      }
    }else{
      AppToast.success("支付成功");
    }
    print('All Parameters: $queryParams');*/
    await waitUntil(() => Global.initialized);
    final User user = _getIt.get<User>();
    final path = deepLink.path;
    await WidgetsBinding.instance.endOfFrame;
    if (path.startsWith('/app/deal/')) {
      final dealId = path.split('/').last;
      Order? order = await Order.getDealByDealId(context: navigatorKey.currentContext!, dealId: (dealId));
      if (order == null) return;
      if (!navigatorKey.currentContext!.mounted) return;
      bool isOwner = user.id == order.owner?.id;
      if (isOwner) {
        await pagePresetByStatus(
          context: navigatorKey.currentContext!,
          order: order,
          user: user,
        ).then((page) {
          Navigator.of(navigatorKey.currentContext!).push(
            MaterialPageRoute(
              builder: (context) => page,
            ),
          );
        });
      } else {
        bool apply = applied(
          order.applicantsId,
          user.id,
        );
        bool cancelledDeal = cannotApply(
          order.cancelRecord,
          order.cancelApplicantsId,
          user.id,
        );
        navigatorKey.currentContext!.loaderOverlay.show();
        await Order.viewDeal(
          order: order,
          context: navigatorKey.currentContext!,
        ).then((deal) {
          if (deal != null) {
            Navigator.of(navigatorKey.currentContext!).push(
              MaterialPageRoute(
                builder: (context) => ViewOrderScreen(
                  enableShare: true,
                  order: deal,
                  floatingButtonColor: apply || cancelledDeal ? AppColor.paragraph.withOpacity(0.2) : AppColor.primary,
                  reportable: true,
                  floatingButtonText: apply
                      ? Text(
                    L10n.of(context)!.applied,
                    style: TextStyle(
                      color: AppColor.paragraph.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  )
                      : cancelledDeal
                      ? Text(
                    L10n.of(context)!.cannotApply,
                    style: TextStyle(
                      color: AppColor.paragraph.withOpacity(0.5),
                      fontSize: 14,
                    ),
                  )
                      : Text(
                    L10n.of(context)!.apply,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                  floatingButtonAction: apply || cancelledDeal
                      ? () {}
                      : () async {
                    await user.updateUserStatus();
                    if (!context.mounted) return;
                    if (!user.isLoggedIn) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AuthenticationScreen(),
                        ),
                      );
                      return;
                    }
                    if (!user.active) {
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotApply2,
                        msg: L10n.of(context)!.inactiveUser,
                      );
                      return;
                    }

                    applyConfirmationDialog(
                      context: context,
                      order: order,
                    );
                  },
                  btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
                ),
              ),
            );
          }
          navigatorKey.currentContext!.loaderOverlay.hide();
        });
      }
    }

    if (path.startsWith('/app/mystery/')){
      final mysteryId = path.split('/').last;

      MysteryDeal deal =  await MysteryApi.getDealByMysteryId(id:mysteryId);
    if(deal.owner?.id == user.id){
      final favorite =   await MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
      Navigator.of(navigatorKey.currentContext!).push(
        MaterialPageRoute(
          builder: (context) => ViewMysteryScreen(deal: deal, initFavorite: favorite),
        ),
      );
    }else{
      bool favorite = false;
      if(user.isLoggedIn){
        favorite =  await MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
      }
      if(navigatorKey.currentContext == null){
        AppToast.success('content is NULL');
      }
      Navigator.of(navigatorKey.currentContext!).push(
        MaterialPageRoute(
          builder: (context) => ViewMysteryScreen(deal: deal, initFavorite: favorite),
        ),
      );
    }

    }

    if (path.startsWith('/app/user/')) {
      final userId = path.split('/').last;
      Partner? partner = await Partner.fetchPartnerById(int.parse(userId));
      if (partner == null) return;
      if (!navigatorKey.currentContext!.mounted) return;
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (context) => PartnerDetailsScreen(partner: partner),
        ),
      );
    }
  }
  if(scheme=='jbjalipaymini' && deepLink.host=='backfromalipay'){
    final data = {
      'uri': deepLink
    };
    PaymentManager.instance.notify(data);
  }


}
