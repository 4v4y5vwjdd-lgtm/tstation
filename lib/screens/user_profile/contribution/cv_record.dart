import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';

import '../../../../enums/mystery_order_status.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/cancellation.dart';
import '../../../../models/mystery_payment.dart';
import '../../../../models/order.dart';
import '../../../../models/refund.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../utils/deal.dart';
import '../../../../utils/misc.dart';
import '../../../enums/order_type.dart';
import '../../../models/cv_model.dart';
import '../../../models/mystery_order.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../utils/common.dart';
import '../../../widgets/composes/app_tag.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_order_api.dart';
import '../mystery_deal_record/cancelled_mystery_screen.dart';
import '../mystery_deal_record/completed_mystery_screen.dart';
import '../mystery_deal_record/mystery_review_screen.dart';
import 'contribution_history_screen.dart';

class CvRecord extends StatelessWidget {
  final CVModel cv;

  const CvRecord({
    super.key,
    required this.cv,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (cv.bizType == bizTypeDeal ||
            cv.bizType == bizTypeDealReview ||
            cv.bizType == bizTypeDealGoodReview) {
          context.loaderOverlay.show();
          Order? order = await Order.getDealById(
            context: context,
            ids: cv.orderId,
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
        } else if (cv.bizType == bizTypeMystery ||
            bizTypeMysteryGoodReview == cv.bizType ||
            cv.bizType == bizTypeMysteryReview) {
          final user = GetIt.instance.get<User>();
          context.loaderOverlay.show();
          try {
            final result = await Future.wait([
              MysteryOrderApi.getOrderById(orderId: cv.orderId!),
              Order.reviewed(cv.orderId!, OrderType.mystery.name)
            ]);
            final order = result[0] as MysteryOrder;
            final isReview = result[1] as bool;
            final status = MysteryOrderStatus.fromId(order.orderStatus!);
            final futures = <Future<dynamic>>[];
            bool isOwner = order.owner!.id == user.id;
            futures.add(MysteryPayment.fetchPaymentDetails(orderId: order.id));
            // 查看是否已评价对方
            if (isReview) {
              futures.add(Order.getReview(
                  recipientId: user.id!,
                  dealId: order.id,
                  type: OrderType.mystery.name));
            }
            final results = await Future.wait(futures);
            final payment = results[0] as MysteryPayment;

            final partner = isOwner ? order.applicant! : order.owner!;
            if (!context.mounted) return;
            if (status == MysteryOrderStatus.rate) {
              if (!isReview) {
                pushScreen(
                    context,
                    MysteryReviewScreen(
                        order: order,
                        partner: partner,
                        payment: payment,
                        isOwner: isOwner));
              } else {
                final review = results[1] as Review?;
                pushScreen(
                    context,
                    CompletedMysteryScreen(
                        order: order,
                        review: review,
                        doRecord: isOwner,
                        payment: payment));
              }
            } else if (status == MysteryOrderStatus.complete) {
              final review = results[1] as Review?;
              pushScreen(
                  context,
                  CompletedMysteryScreen(
                      order: order,
                      review: review,
                      doRecord: isOwner,
                      payment: payment));
            }
          } catch (e, s) {
            getIt.get<Logger>().e(e.toString(), stackTrace: s);
            debugPrint(e.toString());
          } finally {
            if (context.mounted) context.loaderOverlay.hide();
          }
        }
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
                          _getTitleFromCategory(context, cv.bizType),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
                      Text(
                        buildAmount(cv.finalPoints),
                        style: TextStyle(
                          color: !isIncome()
                              ? AppColor.primary
                              : AppColor.secondary,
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
                        localTimezone(cv.createdAt)!,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 12,
                        ),
                      ),
                      if (cv.status == 'pending')
                        AppTag(
                          text: L10n.of(context)!.distributing,
                          bgColor: Color(0xFFE6F0FF),
                          fontSize: 12,
                          textColor: Colors.black,
                        )

                      /*Text(
                        tran.type.localizedName(),
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 12,
                        ),
                      ),*/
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

  String _getTitleFromCategory(BuildContext context, int bizType) {
    if (bizType == bizTypeDeal) {
      return L10n.of(context)!.dealTran;
    } else if (bizType == bizTypeMystery) {
      return L10n.of(context)!.mysteryTran;
    } else if (bizType == bizTypeMysteryReview ||
        bizType == bizTypeDealReview) {
      return L10n.of(context)!.reviewBound;
    } else if (bizType == bizTypeDealGoodReview ||
        bizType == bizTypeMysteryGoodReview) {
      return L10n.of(context)!.goodReviewBound;
    } else if (bizType == bizTypeSystem) {
      if (_isJuryCvRecord(cv)) {
        return L10n.of(context)!.cvBizJuryReward;
      }
      return L10n.of(context)!.membershipReg;
    } else {
      return L10n.of(context)!.membershipReg;
    }
  }

  /// 後端陪審入帳為 biz_type=3，remark 為 deal_jury_case: / mystery_jury_case:；title 為 Jury reward。
  static bool _isJuryCvRecord(CVModel cv) {
    final remark = cv.remark ?? '';
    if (remark.contains('_jury_case:')) {
      return true;
    }
    return (cv.title ?? '').trim().toLowerCase() == 'jury reward';
  }

  bool isIncome() {
    return cv.finalPoints >= 0;
  }

  String buildAmount(num amount) {
    final symbol = amount < 0 ? '-' : '+';
    return symbol + currency.format(amount.abs());
  }
}
