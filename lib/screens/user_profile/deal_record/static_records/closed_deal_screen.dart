import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../../../config/definition.dart';
import '../../../../enums/verify_status.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/layout_box.dart';
import '../../../../widgets/screen/view_order_screen.dart';
import '../../../order/order_screen.dart';
import '../../widgets/deal_record.dart';

GetIt _getIt = GetIt.instance;

class ClosedDealScreen extends StatelessWidget {
  final Order order;
  final Map<String, dynamic>? declinedDetails;
  const ClosedDealScreen({
    super.key,
    required this.order,
    this.declinedDetails,
  });

  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          order.owner?.id == user.id ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                LayoutBox(
                  title: L10n.of(context)!.closedDeal,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Row(
                      children: [
                        Text(
                          '${L10n.of(context)!.closeTime}: ',
                          style: TextStyle(
                            color: AppColor.title,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${localTimezone(order.updateTime)}',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (declinedDetails != null && order.statusId == 34 && order.owner?.id == user.id) ...[
                  const SizedBox(
                    height: 10,
                  ),
                  LayoutBox(
                    title: L10n.of(context)!.failedVerification,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Wrap(
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.failedReason}: ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                    for (var reason in declinedDetails!['reasons']) ...[
                                      Container(
                                        margin: const EdgeInsets.fromLTRB(0, 0, 5, 2),
                                        child: Text(
                                          '#${Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!)}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.paragraph,
                                          ),
                                        ),
                                      ),
                                    ]
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${L10n.of(context)!.detailComment}: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.primary,
                                  ),
                                ),
                                TextSpan(
                                  text: declinedDetails!['comment'] ??
                                      L10n.of(context)!.haveNo + L10n.of(context)!.detailComment,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: L10n.of(context)!.dealDetail,
                  child: DealRecord(
                    order: order,
                    disableDate: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ViewOrderScreen(order: order),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                if (order.verify == VerifyStatus.warning && order.owner?.id == user.id && order.statusId != 17)
                  SizedBox(
                    width: 300,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: FloatingActionButton.extended(
                        // Disable scaling animation
                        heroTag: null,
                        elevation: 0,
                        highlightElevation: 0,
                        backgroundColor: AppColor.primary.withOpacity(0.7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                        label: Text(
                          L10n.of(context)!.editDeal,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => OrderScreen(
                                order: order,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
