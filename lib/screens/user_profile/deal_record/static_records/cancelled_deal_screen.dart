import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/cancellation.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/refund.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/layout_box.dart';
import '../../widgets/deal_record.dart';
import '../partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class CancelledDealScreen extends StatefulWidget {
  final Order? order;
  final int userId;
  final Payment? payment;
  final Cancellation cancellation;
  final Refund? refund;
  final Function()? onWillPop;
  const CancelledDealScreen({
    super.key,
    required this.order,
    required this.payment,
    required this.cancellation,
    this.onWillPop,
    required this.userId,
    this.refund,
  });

  @override
  State<CancelledDealScreen> createState() => _CancelledDealScreenState();
}

class _CancelledDealScreenState extends State<CancelledDealScreen> {
  Refund? _refund;
  bool _refundLoading = false;

  @override
  void initState() {
    super.initState();
    _refund = widget.refund;
    _loadRefundIfNeeded();
  }

  Future<void> _loadRefundIfNeeded() async {
    if (_refund != null || widget.payment?.refundedId == null) return;
    setState(() => _refundLoading = true);
    try {
      final refund = await Refund.fetchRefund(id: widget.payment!.refundedId!);
      if (mounted) {
        setState(() {
          _refund = refund;
          _refundLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _refundLoading = false);
    }
  }

  Widget _buildRefundRows(BuildContext context) {
    if (_refundLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 5),
        child: SizedBox(
          height: 16,
          width: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_refund != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 5),
          Row(
            children: [
              Text(
                '${L10n.of(context)!.refundAmount}: ',
                style: TextStyle(
                  color: AppColor.title,
                  fontSize: 14,
                ),
              ),
              Text(
                formatPrice2(price: _refund?.refundAmount ?? 0),
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ),
          if (_refund?.refundId == null ||
              _refund?.refundStatus == null ||
              _refund?.refundStatus != 'succeeded') ...[
            const SizedBox(height: 5),
            Text(
              L10n.of(context)!.refundTip,
              style: TextStyle(
                color: AppColor.paragraph,
                fontSize: 14,
              ),
            ),
          ] else ...[
            const SizedBox(height: 5),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${L10n.of(context)!.refundId}: ',
                    style: TextStyle(color: AppColor.title, fontSize: 14),
                  ),
                  TextSpan(
                    text: _refund?.refundId ?? '',
                    style: TextStyle(
                      color: AppColor.paragraph,
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                Text(
                  '${L10n.of(context)!.refundTime}: ',
                  style: TextStyle(
                    color: AppColor.title,
                    fontSize: 14,
                  ),
                ),
                Text(
                  localTimezone(_refund?.createdTime) ?? '',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ],
        ],
      );
    }
    if (widget.payment != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          L10n.of(context)!.refundTip,
          style: TextStyle(
            color: AppColor.paragraph,
            fontSize: 14,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final Partner cancelUser = widget.cancellation.cancelUser;
    final User user = _getIt.get<User>();
    final bool isOwner =
        widget.order != null && widget.order!.owner?.id == user.id;
    return CustomWillPopScope(
      onWillPop: () async {
        widget.onWillPop?.call();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              widget.onWillPop != null
                  ? widget.onWillPop?.call()
                  : Navigator.of(context).pop();
            },
          ),
          title: Text(
            L10n.of(context)!.orderContent,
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
                    title: L10n.of(context)!.orderCancelled,
                    titleColor: AppColor.secondary,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${L10n.of(context)!.proposeCancellation}: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.primary,
                                ),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  minimumSize: const Size(0, 0),
                                ),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => PartnerDetailsScreen(
                                        partner: cancelUser,
                                      ),
                                    ),
                                  );
                                },
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.person_sharp,
                                      color: AppColor.paragraph,
                                      size: 18,
                                    ),
                                    Text(
                                      cancelUser.username,
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            children: [
                              Text(
                                '${L10n.of(context)!.startTime}: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.primary,
                                ),
                              ),
                              Text(
                                localTimezone(widget.cancellation.startTime ??
                                    widget.order?.startTime) ??
                                    '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            children: [
                              Text(
                                '${L10n.of(context)!.cancelTime}: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.primary,
                                ),
                              ),
                              Text(
                                localTimezone(widget.cancellation.createTime) ??
                                    '',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Wrap(
                                  runSpacing: 0,
                                  spacing: 0,
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.reason}: ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                    for (var reason
                                    in widget.cancellation.reasons) ...[
                                      Container(
                                        margin: const EdgeInsets.only(right: 5),
                                        child: Text(
                                          '#${reason.get(AppLocalization.currentLocale!)}',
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
                                  text: '${L10n.of(context)!.details}: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.primary,
                                  ),
                                ),
                                TextSpan(
                                  text: widget.cancellation.comment ??
                                      L10n.of(context)!.noDetail,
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
                  if (isOwner && widget.payment != null) ...[
                    const SizedBox(
                      height: 10,
                    ),
                    LayoutBox(
                      title: L10n.of(context)!.paymentDetails,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.orderNumber}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  widget.order?.dealId ??
                                      widget.payment?.orderId ??
                                      '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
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
                                    text:
                                    '${L10n.of(context)!.paymentNumber}: ',
                                    style: TextStyle(
                                        color: AppColor.title, fontSize: 14),
                                  ),
                                  TextSpan(
                                    text: widget.payment?.orderId ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.paymentMethod}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  widget.payment?.paymentMethod ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.paymentTime}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  localTimezone(widget.payment?.paidAt) ??
                                      widget.payment?.paymentTime ??
                                      '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            _buildRefundRows(context),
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
                    titleTrailing: widget.order != null &&
                        widget.order!.finalApplicant != null &&
                        widget.order!.owner != null
                        ? DealCounterpartyHeader(
                      partner: isOwner
                          ? widget.order!.finalApplicant!
                          : widget.order!.owner!,
                      order: widget.order!,
                      isOwner: isOwner,
                      opensProfile: true,
                    )
                        : null,
                    child: widget.order != null
                        ? DealRecord(
                      order: widget.order!,
                      disableDate: true,
                    )
                        : Container(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
