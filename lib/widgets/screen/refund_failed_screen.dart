import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/layout_box.dart';
import '../../../models/mystery_order.dart';
import '../../models/refund_detail.dart';
import '../../models/system_notification.dart';
import '../../screens/user_profile/widgets/deal_record.dart';
import '../../screens/user_profile/widgets/mystery_order_detail_card.dart';


GetIt _getIt = GetIt.instance;

/// 通用退款失败页面，只显示退款信息，不显示取消信息
class RefundFailedScreen extends StatelessWidget {
  final SystemNotification notification;
  final RefundDetail refundDetail;
  final int userId;
  final Function()? onWillPop;

  const RefundFailedScreen({
    super.key,
    required this.refundDetail,
    required this.userId,
    required this.notification,
    this.onWillPop,
  });

  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();

    final dynamic payment = refundDetail.mysteryPayment ?? refundDetail.dealPayment;
    final dynamic dealOrder = refundDetail.mysteryOrder ?? refundDetail.order;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            onWillPop != null ? onWillPop?.call() : Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.refund,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              if (refundDetail.refund.refundStatus != 'succeeded') ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    border: Border.all(color: Colors.red.shade200),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '退款失败', // 你需要在 l10n 里加一个字段
                        style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        notification.notice,
                        style: TextStyle(color: Colors.red, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
              // 支付信息
              LayoutBox(
                title: L10n.of(context)!.paymentDetails,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow(L10n.of(context)!.transactionNumber, payment?.orderId),
                      const SizedBox(height: 5),
                      _buildRow(L10n.of(context)!.paymentNumber, payment?.paymentId),
                      const SizedBox(height: 5),
                      _buildRow(L10n.of(context)!.paymentMethod, payment?.paymentMethod),
                      const SizedBox(height: 5),
                      _buildRow(
                          L10n.of(context)!.paymentTime,
                          localTimezone(payment?.paidAt) ??
                              payment?.paymentTime),
                      const SizedBox(height: 5),
                      _buildRow(L10n.of(context)!.refundAmount,
                          formatPrice2(price: refundDetail.refund.refundAmount ?? 0)),
                      const SizedBox(height: 5),
                      if (refundDetail.refund.refundStatus != 'succeeded') ...[
                        Text(L10n.of(context)!.refundTip,
                            style: TextStyle(color: AppColor.paragraph, fontSize: 14)),
                      ] else ...[
                        _buildRow(L10n.of(context)!.refundId, refundDetail.refund.refundId),
                        const SizedBox(height: 5),
                        _buildRow(
                            L10n.of(context)!.refundTime,
                            localTimezone(refundDetail.refund.createdTime)),
                      ]
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // 订单信息
              LayoutBox(
                title: dealOrder is MysteryOrder
                    ? L10n.of(context)!.mysteryDetail
                    : L10n.of(context)!.dealDetail,
                child: dealOrder != null
                    ? dealOrder is MysteryOrder
                    ? MysteryOrderDetailCard(
                    order: dealOrder,
                    isPublisher: dealOrder.owner?.id == user.id)
                    : DealRecord(order: dealOrder, disableDate: true)
                    : Container(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String title, String? value) {
    return Row(
      children: [
        Text('$title: ', style: TextStyle(color: AppColor.title, fontSize: 14)),
        Flexible(
          child: Text(value ?? '', style: TextStyle(color: AppColor.paragraph, fontSize: 14)),
        ),
      ],
    );
  }
}