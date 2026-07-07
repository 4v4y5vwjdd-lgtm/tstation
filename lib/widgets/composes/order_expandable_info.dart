import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/payment.dart';
import '../../styles/color.dart';
import '../../utils/misc.dart';
import '../layout_box.dart';

class OrderExpandableInfo extends StatefulWidget {
  final Order order;
  final Payment? payment;
  final bool isOwner;
  /// 展開後附加行（如評價頁的完成時間、確認時間）。
  final List<Widget>? expandedTrailingChildren;
  /// 覆蓋右側狀態文案（如爭議回應頁的「沒有完成」）；未設則用訂單狀態名。
  final String? statusText;

  const OrderExpandableInfo({
    super.key,
    required this.order,
    required this.isOwner,
    this.payment,
    this.expandedTrailingChildren,
    this.statusText,
  });

  @override
  State<OrderExpandableInfo> createState() => _OrderExpandableInfoState();
}

class _OrderExpandableInfoState extends State<OrderExpandableInfo> {
  bool _isExpanded = false;
  int? endTime;

  @override
  void initState() {
    endTime = (widget.order.startTime!.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBox(
      titleTrailing: Text(
        widget.statusText ??
            (widget.isOwner
                ? widget.order.statusName
                : widget.order.acceptStatusName) ??
            '',
        style: TextStyle(
          color: AppColor.secondary,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
      title: '',
      // 左侧显示“订单信息”和箭头
      subtitleWidget: Expanded(child: Align(
        alignment: Alignment.centerLeft,
        child:  GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                L10n.of(context)!.orderContent,
                style: TextStyle(
                  fontSize: 16,
                  color: AppColor.title,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(
                _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                color: AppColor.paragraph,
                size: 20,
              ),
            ],
          ),
        ),
      ),),
      child: Padding(padding: EdgeInsets.only(top: 10), child: AnimatedCrossFade(
        duration: const Duration(milliseconds: 200),
        crossFadeState: _isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,

        firstChild: const SizedBox(width: double.infinity),
        secondChild: Padding(
          padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildRow(L10n.of(context)!.orderNumber, widget.order.dealId),
              if (widget.isOwner) ...[
                _buildRow(L10n.of(context)!.paymentNumber, widget.payment?.orderId),
                _buildRow(L10n.of(context)!.paymentMethod, widget.payment?.paymentMethod),
                _buildRow(
                  L10n.of(context)!.paymentTime,
                  localTimezone(widget.payment?.paidAt) ?? widget.payment?.paymentTime ,
                ),
              ],
              _buildRow(
                L10n.of(context)!.startTime,
                localTimezone(widget.order.startTime),
              ),
              if (widget.isOwner &&
                  widget.order.evident == null &&
                  widget.order.completedRemarks == null &&
                  widget.order.completeTime != null)
                _buildRow(
                  L10n.of(context)!.finishTime,
                  localTimezone(widget.order.completeTime)!,
                ),

              if (!widget.isOwner &&
                  widget.order.acceptStatusId == 21 &&
                  endTime != null &&
                  DateTime.now().isBefore(DateTime.fromMillisecondsSinceEpoch(endTime!)))
                Padding(
                  padding: const EdgeInsets.only(top: 5.0),
                  child: Text(
                    L10n.of(context)!.finishTimeLimit(Global.settings['finish_time']),
                    style: TextStyle(fontSize: 14, color: AppColor.secondary),
                  ),
                ),
              if (widget.expandedTrailingChildren != null)
                ...widget.expandedTrailingChildren!,
            ],
          ),
        ),
      ),),
    );
  }

  Widget _buildRow(String label, String? value) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ', style: TextStyle(color: AppColor.title, fontSize: 14)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
