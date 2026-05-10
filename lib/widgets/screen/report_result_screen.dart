import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/deal_report.dart';
import '../../models/deal_verification.dart';
import '../../models/mystery_deal.dart';
import '../../models/mystery_report.dart';
import '../../models/reason.dart';
import '../../screens/user_profile/widgets/deal_record.dart';
import '../../screens/user_profile/widgets/mystery_deal_record.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../layout_box.dart';

class ReportResultScreen extends StatelessWidget{
  final dynamic order;
  final DealReport? dealReport;
  final MysteryReport? mysteryReport;
  const ReportResultScreen({
    super.key,
    required this.order,
    this.dealReport,
    this.mysteryReport
});
  @override
  Widget build(BuildContext context) {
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
          L10n.of(context)!.reportResult,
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
              // 订单信息
              LayoutBox(
                title: order is MysteryDeal
                    ?  L10n.of(context)!.dealDetail
                    : L10n.of(context)!.dealDetail,
                child: order != null
                    ? order is MysteryDeal
                    ? MysteryDealRecord(deal: order,)
                    : DealRecord(order: order, disableDate: true)
                    : Container(),
              ),
              // 举报信息部分
              if (dealReport != null) ...[
                const SizedBox(height: 16),
                _reportInfo(context, dealReport!.reasons, dealReport!.comment,
                    dealReport!.dealVerify, dealReport!.verification)
              ],
              if(mysteryReport != null)...[
                const SizedBox(height: 16),
                _reportInfo(context, mysteryReport!.reasons, mysteryReport!.comment,
                    mysteryReport!.dealVerify, mysteryReport!.verification)
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _reportInfo(
      BuildContext context,
      List<Reason> reasons,
      String comment,
      String dealVerify,
      DealVerification? verification,

      ){
    return LayoutBox(
      title: L10n.of(context)!.reportInfo,
      child: Padding(padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          /// ===== 举报信息 =====
          Text(
            L10n.of(context)!.reportReason,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColor.title,
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: reasons.map((reason) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColor.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  reason.text.get(AppLocalization.currentLocale!),
                  style:  TextStyle(
                    color:AppColor.primary,
                    fontSize: 13,
                  ),
                ),
              );
            }).toList(),
          ),

          /// 举报备注
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildInfoBlock(
              title: L10n.of(context)!.comment,
              content: comment,
            ),
          ],

          const SizedBox(height: 20),

          /// ===== 审核信息 =====
          Row(
            children: [
              Text(
                L10n.of(context)!.verificationResult,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColor.title,
                ),
              ),
              const SizedBox(width: 8),

              /// 状态标签
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: verification != null
                      ? AppColor.secondary.withOpacity(0.1)
                      : AppColor.paragraph.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  /*'dealReport!.verification != null
                                  ? L10n.of(context)!.completed
                                  : L10n.of(context)!.pendingVerification'*/dealVerify,
                  style: TextStyle(
                    fontSize: 12,
                    color: verification != null
                        ? AppColor.secondary
                        : AppColor.paragraph,
                  ),
                ),
              )
            ],
          ),

          const SizedBox(height: 10),

          /// 已审核
          if (verification != null) ...[
            /// 审核原因
            if (verification.reason.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: verification.reason.map((reason) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColor.secondary.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      reason.text.get(AppLocalization.currentLocale!),
                      style: TextStyle(
                        color: AppColor.secondary,
                        fontSize: 13,
                      ),
                    ),
                  );
                }).toList(),
              ),

            /// 审核评论
            if (verification.comment.isNotEmpty) ...[
              const SizedBox(height: 12),
              _buildInfoBlock(
                title: L10n.of(context)!.comment,
                content: verification.comment,
              ),
            ],
          ]
          else
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                L10n.of(context)!.pendingVerification,
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 13,
                ),
              ),
            ),
        ],
      ),),
    );
  }

  Widget _buildInfoBlock({
    required String title,
    required String content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColor.paragraph.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: AppColor.paragraph,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: TextStyle(
              color: AppColor.title,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

}