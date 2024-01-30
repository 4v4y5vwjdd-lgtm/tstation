import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/payment.dart';
import '../../../../models/user.dart';
import '../../../../styles/box_decoration.dart';
import '../../../../styles/color.dart';
import '../../../../utils/deal.dart';
import '../../../../utils/misc.dart';

class PaymentRecord extends StatelessWidget {
  final Payment payment;
  final bool isOwner;
  const PaymentRecord({
    super.key,
    required this.payment,
    required this.isOwner,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        context.loaderOverlay.show();
        Widget page = await pagePresetByStatus(
          order: await Order.getDealById(
            context: context,
            ids: payment.dealId,
          ),
          user: GetIt.instance.get<User>(),
          isCreatedDeals: isOwner,
          context: context,
        );
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => page,
          ),
        );
        context.loaderOverlay.hide();
      },
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: roundedBoxWithShadow,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.3,
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          VerticalDivider(
                            thickness: 1.5,
                            width: 0,
                            color: AppColor.secondary,
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Text(
                            payment.paymentTime!,
                            style: TextStyle(
                              color: AppColor.paragraph,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.3,
                    child: Column(
                      children: [
                        Text(
                          payment.paymentMethod!,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(
                          height: 3,
                        ),
                        Text(
                          '${L10n.of(context)!.deal}: ${payment.dealId.toString()}',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 12,
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.3,
                    child: Text(
                      priceFormat(
                        price: payment.amount,
                        locale: Localizations.localeOf(context).toString(),
                        context: context,
                      ),
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
