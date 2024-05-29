import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../models/order.dart';
import '../../../../models/transaction.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../utils/deal.dart';
import '../../../../utils/misc.dart';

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
        context.loaderOverlay.show();
        Order? order = await Order.getDealById(
          context: context,
          ids: tran.order.id,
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
                          tran.order.title,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                      Text(
                        '${tran.flowIn == null ? '-' : '+'}\$${tran.flowIn ?? tran.flowOut!}',
                        style: TextStyle(
                          color: tran.flowIn == null ? AppColor.primary : AppColor.secondary,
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
}
