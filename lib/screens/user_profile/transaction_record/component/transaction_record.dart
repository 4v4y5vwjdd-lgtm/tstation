import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:path/path.dart';

import '../../../../config/definition.dart';
import '../../../../enums/mystery_order_status.dart';
import '../../../../enums/order_type.dart';
import '../../../../enums/transaction_type.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/cancellation.dart';
import '../../../../models/mystery_payment.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/refund.dart';
import '../../../../models/review.dart';
import '../../../../models/transaction.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../utils/biz_type_id.dart';
import '../../../../utils/common.dart';
import '../../../../utils/deal.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/composes/app_tag.dart';
import '../../../order/apis/mystery_order_api.dart';
import '../../deal_record/partner_do_deal_screen.dart';
import '../../mystery_deal_record/cancelled_mystery_screen.dart';
import '../../mystery_deal_record/completed_mystery_screen.dart';
import '../../mystery_deal_record/mystery_review_screen.dart';
import '../../mystery_deal_record/waiting_mystery_screen.dart';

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
        if(tran.category == BizTypeID.transDeal){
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
        else if(tran.category == BizTypeID.transMystery || BizTypeID.transService == tran.category){
          final user = GetIt.instance.get<User>();
          context.loaderOverlay.show();
          final order = await MysteryOrderApi.getOrderById(orderId: tran.dealId!);
          final status = MysteryOrderStatus.fromId(order.orderStatus!);
          if(!context.mounted)return;
          if(status == MysteryOrderStatus.cancel){
            final res = await Future.wait([
              MysteryPayment.fetchPaymentDetails(
                orderId: order.id,
              ),
              Cancellation.fetchByOrderId(orderId: order.id)
            ]);
            MysteryPayment? payment =  res[0] as MysteryPayment?;
            Cancellation? cancellation = res[1] as Cancellation?;
            Refund? refund;
            if(payment != null && payment.refundedId != null){
              refund = await Refund.fetchRefund(id: payment.refundedId!);
            }
            if (!context.mounted) return;
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CancelledMysteryScreen(
                  order: order,
                  payment: payment,
                  cancellation: cancellation!,
                  userId: user.id!,
                  refund: refund,),
              ),
            );
            context.loaderOverlay.hide();
          }
          else if(status == MysteryOrderStatus.executing){
            final payment = await MysteryPayment.fetchPaymentDetails(
              orderId: order.id,
            );
            bool isOwner = !(user.id == order.applicantId);
            if(!context.mounted) return;
            if(isOwner){
              pushScreen(context, WaitingMysteryScreen(order: order, partner: order.applicant!, isApplicant: false, payment: payment));
            }else{
              pushScreen(context, WaitingMysteryScreen(order: order, partner: order.owner!, isApplicant: true, payment: payment));
            }
          }else if(status == MysteryOrderStatus.complete){
            bool isOwner = !(user.id == order.applicantId);
            var res = await Future.wait([
              Order.getReview(recipientId: user.id!, dealId: order.id, type: OrderType.mystery.name),
              MysteryPayment.fetchPaymentDetails(orderId: order.id)
            ]);
            Review? review = res[0] as Review?;
            MysteryPayment? payment = res[1] as MysteryPayment?;
            if(!context.mounted)return;
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CompletedMysteryScreen(
                  order: order,
                  review: review,
                  doRecord: isOwner,
                  payment: payment,
                ),
              ),
            );
          }else if(status == MysteryOrderStatus.rate){
            final isReview = await Order.reviewed(order.id, OrderType.mystery.name);
            final status = MysteryOrderStatus.fromId(order.orderStatus!);
            final futures = <Future<dynamic>>[];
            bool isOwner = order.owner!.id == user.id;
            futures.add(MysteryPayment.fetchPaymentDetails(orderId: order.id));
            // 查看是否已评价对方
            if(isReview){
              futures.add(Order.getReview(recipientId: user.id!, dealId: order.id, type: OrderType.mystery.name));
            }
            final results = await Future.wait(futures);
            final payment = results[0] as MysteryPayment;

            final partner = isOwner ? order.applicant! : order.owner!;
            if(!context.mounted)return;
            if(status == MysteryOrderStatus.rate){
              if(!isReview){
                pushScreen(context, MysteryReviewScreen(order: order, partner: partner, payment: payment, isOwner: isOwner));
              }else{
                final review = results[1] as Review?;
                pushScreen(context, CompletedMysteryScreen(order: order, review: review, doRecord: isOwner, payment: payment));
              }
            }else if(status == MysteryOrderStatus.complete){
              final review = results[1] as Review?;
              pushScreen(context, CompletedMysteryScreen(order: order, review: review, doRecord: isOwner, payment: payment));
            }
          }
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
                          tran.typeName.get(AppLocalization.currentLocale!),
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
                  const SizedBox(
                    height: 10,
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
    return !(tran.type == TransactionType.accept || tran.type == TransactionType.withdrawn);
  }

  String buildAmount(num amount) {
    String symbol = '';
    if (tran.type == TransactionType.accept ||
        tran.type == TransactionType.withdrawn) {
      symbol = '-';
    } else {
      symbol = '+';
    }
    return symbol + formatPrice2(price: amount.abs());
  }
}
