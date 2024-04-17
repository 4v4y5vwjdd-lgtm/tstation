import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/order.dart';
import '../../../models/user.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';

class CancelRecord extends StatelessWidget {
  final Order order;
  final Function()? onTap;
  const CancelRecord({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final User user = GetIt.instance.get<User>();
    return GestureDetector(
      onTap: () {
        onTap?.call();
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(10.0),
        margin: const EdgeInsets.all(8),
        decoration: roundedBoxWithShadow,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      user.id == order.cancelUserId ? '被取消者' : L10n.of(context)!.proposer,
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColor.primary,
                      ),
                    ),
                    Icon(
                      Icons.person_sharp,
                      color: AppColor.primary,
                      size: 20,
                    ),
                    Text(
                      (user.id == order.owner?.id ? order.opposedUsername : order.owner?.username) ?? '',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColor.primary,
                      ),
                    ),
                  ],
                ),
                Text(
                  DateFormat('yyyy-MM-dd').format(order.cancelTime!).toString(),
                  style: const TextStyle(
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
