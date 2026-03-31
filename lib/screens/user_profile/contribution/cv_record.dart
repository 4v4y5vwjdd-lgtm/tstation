import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../enums/mystery_order_status.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/cancellation.dart';
import '../../../../models/mystery_payment.dart';
import '../../../../models/order.dart';
import '../../../../models/refund.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../utils/deal.dart';
import '../../../../utils/misc.dart';
import '../../../models/cv_model.dart';
import '../../../models/review.dart';
import '../../order/apis/mystery_order_api.dart';
import '../mystery_deal_record/cancelled_mystery_screen.dart';
import 'contribution_history_screen.dart';

class CvRecord extends StatelessWidget {
  final CVModel cv;
  const CvRecord({
    super.key,
    required this.cv,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if(cv.bizType == bizTypeDeal){
          context.loaderOverlay.show();
          Order? order = await Order.getDealById(
            context: context,
            ids: cv.orderId,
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
        }else if(cv.bizType == bizTypeMystery){
          final user = GetIt.instance.get<User>();
          context.loaderOverlay.show();
          try{
            final order = await MysteryOrderApi.getOrderById(orderId: cv.orderId!);
            final status = MysteryOrderStatus.fromId(order.orderStatus!);
            if(status == MysteryOrderStatus.rate){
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
          }catch(e){

          }finally{
            if(context.mounted)context.loaderOverlay.hide();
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
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _getTitleFromCategory(context, cv.bizType),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                      Text(
                        buildAmount(cv.finalPoints),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        localTimezone(cv.createdAt)!,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 12,
                        ),
                      ),
                      /*Text(
                        tran.type.localizedName(),
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 12,
                        ),
                      ),*/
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

  String _getTitleFromCategory(BuildContext context, int bizType){
    if(bizType == bizTypeDeal){
      return L10n.of(context)!.dealTran;
    }else if(bizType == bizTypeMystery){
      return L10n.of(context)!.mysteryTran;
    }
    else{
      return L10n.of(context)!.membershipReg;
    }
  }

  bool isIncome(){
    return cv.actionType == actionTypeIncome;
  }

  String buildAmount(num amount) {
    String symbol = '';
    if (cv.actionType == actionTypeDebiting) {
      symbol = '-';
    } else {
      symbol = '+';
    }
    return symbol + currency.format(amount);
  }
}
