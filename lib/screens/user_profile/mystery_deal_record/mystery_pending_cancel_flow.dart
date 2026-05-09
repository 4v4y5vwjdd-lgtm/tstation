import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../l10n/l10n.dart';
import '../../../utils/dialog.dart';
import '../../../utils/toast.dart';
import '../../order/apis/mystery_order_api.dart';

/// 盲盒订单「待买家支付」时提出取消
Future<void> runProposeCancelPendingMysteryPaymentFlow({
  required BuildContext context,
  required int orderId,
  Future<void> Function()? onCancelSuccess,
}) async {
  context.loaderOverlay.show();
  try {
    final fresh = await MysteryOrderApi.getOrderById(orderId: orderId);
    if (!context.mounted) return;
    if (MysteryOrderStatus.fromId(fresh.orderStatus!) !=
        MysteryOrderStatus.pending) {
      AppToast.alert(L10n.of(context)!.orderUpdatedTip);
      return;
    }
  } catch (e, s) {
    GetIt.I.get<Logger>().e(e, stackTrace: s);
    if (context.mounted) AppToast.alert(L10n.of(context)!.unknownError);
    return;
  } finally {
    if (context.mounted) context.loaderOverlay.hide();
  }

  if (!context.mounted) return;

  await showConfirmDialog(
    context: context,
    title: L10n.of(context)!.cancelApply,
    msg: L10n.of(context)!.sureCancelApply2,
    onConfirm: () async {
      context.loaderOverlay.show();
      try {
        final again =
            await MysteryOrderApi.getOrderById(orderId: orderId);
        if (!context.mounted) return;
        if (MysteryOrderStatus.fromId(again.orderStatus!) !=
            MysteryOrderStatus.pending) {
          AppToast.alert(L10n.of(context)!.orderUpdatedTip);
          return;
        }
        await MysteryOrderApi.cancelApply(orderId: orderId);
        if (!context.mounted) return;
        AppToast.success(L10n.of(context)!.cancelApply);
        await onCancelSuccess?.call();
      } catch (e, s) {
        GetIt.I.get<Logger>().e(e, stackTrace: s);
        if (context.mounted) AppToast.alert(L10n.of(context)!.unknownError);
      } finally {
        if (context.mounted) context.loaderOverlay.hide();
      }
    },
  );
}
