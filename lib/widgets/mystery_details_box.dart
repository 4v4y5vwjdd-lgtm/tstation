
import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';
import '../models/mystery_order.dart';
import '../models/partner.dart';
import '../screens/user_profile/widgets/mystery_order_detail_card.dart';
import 'layout_box.dart';

class MysteryDetailsBox extends StatelessWidget {
  final MysteryOrder order;
  final bool isOwner;
  final Partner? counterparty;
  final bool showBackground;
  final bool showContent;
  final bool titleAlignedWithPrice;
  final bool showOrderTitle;
  final Widget? childWidget;

  const MysteryDetailsBox({
    super.key,
    required this.order,
    required this.isOwner,
    this.counterparty,
    this.childWidget,
    this.showBackground = true,
    this.showContent = true,
    this.titleAlignedWithPrice = false,
    this.showOrderTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBox(
      title: L10n.of(context)!.dealDetail,
      child: childWidget ??
          MysteryOrderDetailCard(
            order: order,
            isPublisher: isOwner,
            counterparty: counterparty,
            showBackground: showBackground,
            showContent: showContent,
            titleAlignedWithPrice: titleAlignedWithPrice,
            showOrderTitle: showOrderTitle,
          ),
    );
  }
}
