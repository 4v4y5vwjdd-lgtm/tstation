

import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';
import '../models/mystery_order.dart';
import '../screens/user_profile/widgets/mystery_order_detail_card.dart';
import '../styles/color.dart';
import '../utils/misc.dart';
import 'layout_box.dart';

class MysteryDetailsBox extends StatelessWidget{
  final MysteryOrder order;
  final bool isOwner;
  final bool showBackground;
  final Widget? childWidget;
  final Color? priceColor;

  const MysteryDetailsBox({
    super.key,
    required this.order,
    required this.isOwner,
    this.childWidget,
    this.showBackground = true,
    this.priceColor,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBox(
      title: order.isMystery ? L10n.of(context)!.mysteryDetail : L10n.of(context)!.serviceDetail,
      subtitleWidget: Padding(
        padding: const EdgeInsets.only(right: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.of(context)!.price,
              style: TextStyle(fontSize: 12, color: AppColor.paragraph),
            ),
            SizedBox(width: 2,),
            Text(
              formatPrice2(price: order.price),
              style: TextStyle(
                fontSize: 16,
                color: priceColor ?? AppColor.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      child: childWidget ?? MysteryOrderDetailCard(
        order: order,
        isPublisher: isOwner,
        showBackground: showBackground,
      ),
    );
  }

}