import 'package:flutter/material.dart';

import '../../../../models/payment.dart';
import '../../../../styles/color.dart';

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
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.33,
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
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.33,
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
                        '任務: ${payment.dealId.toString()}',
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
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Text(
                      '\$123',
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.end,
                    ),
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
