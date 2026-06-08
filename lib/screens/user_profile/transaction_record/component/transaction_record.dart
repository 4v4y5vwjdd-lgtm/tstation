import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../../config/definition.dart';
import '../../../../enums/transaction_type.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/cancellation.dart';
import '../../../../models/not_completed.dart';
import '../../../../models/order.dart';
import '../../../../models/payment.dart';
import '../../../../models/refund.dart';
import '../../../../models/refund_detail.dart';
import '../../../../models/transaction.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../utils/biz_type_id.dart';
import '../../../../utils/common.dart';
import '../../../../utils/deal.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/order_route_helper.dart';
import '../../../../widgets/composes/app_tag.dart';
import '../../../authentication/authentication_screen.dart';
import '../../deal_record/static_records/cancelled_deal_screen.dart';
import '../../deal_record/static_records/failed_deal_screen.dart';
import 'withdraw_detail_screen.dart';

class TransactionRecord extends StatelessWidget {
  final Transaction tran;
  const TransactionRecord({
    super.key,
    required this.tran,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if(tran.category == BizTypeID.transDeal ){
          context.loaderOverlay.show();
          Order? order = await Order.getDealById(
            context: context,
            ids: tran.dealId,
            disabledCountry: true,
          );
          if (!context.mounted) return;
          Widget page = await pagePresetByStatus(
            order: order!,
            user: GetIt.instance.get<User>(),
            context: context,
          );
          if (!context.mounted) return;
          if (page is! Container) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => page,
              ),
            );
          }
          context.loaderOverlay.hide();
        }
        else if(tran.category == BizTypeID.transRefund){
          try{
            context.loaderOverlay.show();
            final res = await Future.wait([
              Payment.fetchPayment(paymentId: tran.id),
              Order.getDealById(context: context, ids: tran.dealId, disabledCountry: true),
            ]);
            final Payment? pay = await res[0];
            final Order? order = await res[1];
            if(pay==null || pay.refundedId == null || order==null) return;
            Refund? refund = await Refund.fetchRefund(id: pay.refundedId!);
            if(refund == null) return;
            if(refund.refundType != 'failure'){
              Cancellation? cancellation = await Cancellation.fetchById(id: refund.refundReasonId);
              if(cancellation == null)return;
              if(!context.mounted)return;
              final user = GetIt.instance.get<User>();
              pushScreen(context, CancelledDealScreen(order: order, payment: pay, cancellation: cancellation, userId: user.id!));
            }else{
              NotCompleted? notCompleted = await NotCompleted.getNotCompleted(refund.refundReasonId);
              if(notCompleted == null)return;
              if(!context.mounted)return;
              pushScreen(context, FailedDealScreen(isOwner: true, payment: pay, notCompleted: notCompleted, order: order, refund: refund,));
            }

          }catch(e, s){
            GetIt.instance.get<Logger>().e(e, stackTrace: s);
          }finally{
            if(context.mounted)context.loaderOverlay.hide();
          }
        }
        else if(BizTypeID.isMysteryTrans(tran.category)){
          await OrderRouteHelper.navigatorByStatus( orderId: tran.dealId!);
        }
        else if(tran.category == BizTypeID.transWithdraw || tran.category == BizTypeID.transReturn){
          pushScreen(context, WithdrawDetailScreen(transactionId: tran.dealId!,));
        }

      },
      child: Container(
        color: Colors.transparent,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _transactionTitle(context),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                      Text(
                        buildAmount(tran.amount),
                        style: TextStyle(
                          color: !isIncome()  ? AppColor.primary : AppColor.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ],
                  ),
                  if (_isOrderPaymentListing(tran) &&
                      (tran.listingTitle ?? '').trim().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        tran.listingTitle!.trim(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                  SizedBox(
                    height: _hasOrderListingSubtitle(tran) ? 6 : 10,
                  ),
                  if(tran.category == BizTypeID.transJieB)...[
                    Row(children: [Text(
                      L10n.of(context)!.jieBAccountPartner(tran.targetName ?? ''),
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 12,
                      ),
                    ),],),
                    const SizedBox(
                      height: 10,
                    ),
                  ],
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localTimezone(tran.createTime)!,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 12,
                        ),
                      ),
                      // Text(
                      //   tran.type.localizedName(),
                      //   style: TextStyle(
                      //     color: AppColor.paragraph,
                      //     fontSize: 12,
                      //   ),
                      // ),
                      if(tran.status == 'processing' && tran.category == BizTypeID.transWithdraw)
                        AppTag(text: L10n.of(context)!.paying)

                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  bool isIncome(){
    return (!(tran.type == TransactionType.accept || tran.type == TransactionType.withdrawn) && tran.amount > 0);
  }

  bool _isOrderPaymentListing(Transaction tran) {
    final c = tran.category;
    return c == BizTypeID.transDeal ||
        c == BizTypeID.transService ||
        c == BizTypeID.transMystery ||
        c == BizTypeID.transRefund ||
        c == BizTypeID.transServiceRefund ||
        c == BizTypeID.transMysteryRefund;
  }

  bool _hasOrderListingSubtitle(Transaction tran) {
    return _isOrderPaymentListing(tran) &&
        (tran.listingTitle ?? '').trim().isNotEmpty;
  }

  /// 任務 / 服務 / 盲盒訂單流水：標題依列表金額正負。
  String _transactionTitle(BuildContext context) {
    final int c = tran.category;
    if (c != BizTypeID.transDeal &&
        c != BizTypeID.transService &&
        c != BizTypeID.transMystery) {
      return tran.typeName.get(AppLocalization.currentLocale!);
    }
    final bool displayNegative =
        tran.type == TransactionType.accept ||
            tran.type == TransactionType.withdrawn;
    return displayNegative
        ? L10n.of(context)!.buyTimeOrder
        : L10n.of(context)!.sellTimeOrder;
  }

  String buildAmount(num amount) {
    String symbol = '';
    if (tran.type == TransactionType.accept ||
        tran.type == TransactionType.withdrawn) {
      symbol = '-';
    } else {
      if(tran.amount > 0){
        symbol = '+';
      }else{
        symbol = '-';
      }
    }
    return symbol + formatPrice2(price: amount.abs());
  }
}
