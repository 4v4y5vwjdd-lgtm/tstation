import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:path/path.dart';

import '../../../../enums/mystery_order_status.dart';
import '../../../../enums/transaction_type.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/cancellation.dart';
import '../../../../models/mystery_payment.dart';
import '../../../../models/order.dart';
import '../../../../models/refund.dart';
import '../../../../models/transaction.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../utils/deal.dart';
import '../../../../utils/misc.dart';
import '../../../order/apis/mystery_order_api.dart';
import '../../mystery_deal_record/cancelled_mystery_screen.dart';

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
        if(tran.category == 'deal'){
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
        }else if(tran.category == 'mystery'){
          final user = GetIt.instance.get<User>();
          context.loaderOverlay.show();
          final order = await MysteryOrderApi.getOrderById(orderId: tran.dealId!);
          final status = MysteryOrderStatus.fromId(order.orderStatus!);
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
                          /*tran.order.title*/_getTitleFromCategory(context, tran.category),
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
                      Text(
                        tran.type.localizedName(),
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 12,
                        ),
                      ),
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

  String _getTitleFromCategory(BuildContext context, String category){
    if(category == 'deal'){
      return L10n.of(context)!.dealTran;
    }else if(category == 'mystery'){
      return L10n.of(context)!.mysteryTran;
    }else if(category == 'service'){
      return L10n.of(context)!.serviceTran;
    }
    else if(category == 'withdrawn'){
      return L10n.of(context)!.withdraw;
    }
    else{
      return L10n.of(context)!.membershipReg;
    }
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
