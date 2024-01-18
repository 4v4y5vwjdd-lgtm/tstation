import 'package:flutter/material.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/payment.dart';
import '../../../../styles/color.dart';
import '../../../../utils/misc.dart';

class PaymentRecord extends StatelessWidget {
  final Payment payment;
  const PaymentRecord({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(5.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.3,
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        VerticalDivider(
                          thickness: 1.5,
                          color: AppColor.secondary,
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
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          Divider(
            color: AppColor.paragraph,
          )
        ],
      ),
    );
  }
}
