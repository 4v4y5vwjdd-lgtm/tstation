import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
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
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          order.ownerId == user.id ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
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
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.closedDeal,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${L10n.of(context)!.closeTime}: ${localTimezone(order.updateTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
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
                if (declinedDetails != null && order.statusId == 34) ...[
                  const SizedBox(
                    height: 10,
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: const Color.fromRGBO(255, 255, 255, 1),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.18),
                          spreadRadius: 1,
                          blurRadius: 2,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Text(
                                L10n.of(context)!.failedVerification,
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: MediaQuery.of(context).size.width * 0.9,
                          height: 1.2,
                          color: AppColor.secondary,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Text(
                          '${L10n.of(context)!.failedReason}: ',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColor.primary,
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width,
                          child: Wrap(
                            runSpacing: 5,
                            spacing: 5,
                            children: [
                              for (var reason in declinedDetails!['reasons']) ...[
                                Text(
                                  '#${Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!)}',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ]
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Text(
                          '${L10n.of(context)!.detailComment}: ',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColor.primary,
                          ),
                        ),
                        Text(
                          declinedDetails!['comment'] ?? L10n.of(context)!.haveNo + L10n.of(context)!.detailComment,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.dealDetail,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: DealRecord(
                          order: order,
                          disableDate: true,
                          onTap: () async {
                            if ((await Connectivity().checkConnectivity()) != ConnectivityResult.none &&
                                context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                    order: order,
                                  ),
                                ),
                              );
                            } else {
                              AppToast.alert(L10n.of(context)!.noConnection);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                if ((order.verify == 'warning' || order.verify == 'declined') && order.ownerId == user.id)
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
