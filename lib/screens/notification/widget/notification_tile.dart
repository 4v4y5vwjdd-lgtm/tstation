
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../enums/verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/app_notification.dart';
import '../../../models/cancellation.dart';
import '../../../models/deal_notification.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/order.dart';
import '../../../models/system_notification.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/navigation.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../user_profile/deal_record/do_mystery_screen.dart';
import '../../user_profile/deal_record/post_mystery_screen.dart';
import '../../user_profile/deal_record/review_screen.dart';
import '../../user_profile/deal_record/static_records/closed_deal_screen.dart';
import '../../user_profile/mystery_deal_record/cancelled_mystery_screen.dart';
import '../../jury/jury_dispute_entry.dart';
import '../../user_profile/user_inactive_screen.dart';

class NotificationTile extends StatefulWidget {
  final AppNotification notification;
  final Function(int?)? onRead;
  const NotificationTile({
    super.key,
    required this.notification,
    this.onRead,
  });

  @override
  State<NotificationTile> createState() => _NotificationTileState();
}

class _NotificationTileState extends State<NotificationTile> {
  @override
  Widget build(BuildContext context) {
    final mNotification = widget.notification;
    if(mNotification.type == 'deal'){
      final notification = mNotification.notification as DealNotification;
      final order = notification.order as Order;
      final bool hasImage = order.thumbUrls.isNotEmpty;
      final User user = GetIt.instance.get<User>();
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: GestureDetector(
          onTap: () async {
            await handleDeal(context, notification, user);
          },
          child: Stack(
            children: [
              LayoutBox(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Text(
                                notification.text.get(AppLocalization.currentLocale!),
                                style: const TextStyle(
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            timeAgoDisplay(notification.createdAt),
                            style: const TextStyle(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasImage)
                            Container(
                              height: 50,
                              width: 50,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: appNetworkImage(
                                    order.thumbUrls.isEmpty
                                        ? order.imageUrls[0].toString()
                                        : order.thumbUrls[0].toString(),
                                  ),
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColor.paragraph.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                            ),
                          if (notification.order != null)
                            Expanded(
                              child: Text(
                                order.title,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 12,
                                ),
                              ),
                            )
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              /// Unread dot
              if (notification.readAt == null)
                Positioned(
                  left: 3,
                  top: 3,
                  child: Container(
                    height: 8,
                    width: 8,
                    decoration: BoxDecoration(
                      color: AppColor.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
            ],
          ),
        ),
      );
    }else if(mNotification.type == 'mystery'){
      final notification = mNotification.notification as DealNotification;
      final order = notification.order as MysteryOrder?;
      final bool hasImage = order?.thumbUrls.isNotEmpty ?? false;
      final User user = GetIt.instance.get<User>();
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: GestureDetector(
          onTap: () async {
            final noticeId = notification.noticeId;

            switch(noticeId){
              case 1:
              // 有新的接单者
                _pushPage(PostMysteryScreen(tabIndex: 1));
                break;
              case 2:
              // 选中待支付
                _pushPage(DoMysteryScreen(tabIndex: 1));
                break;
              case 3:
              // 任务完成待确认
                _pushPage(DoMysteryScreen(tabIndex: 2));
                break;
              case 4:
              // 任务完成待评价
                _pushPage(PostMysteryScreen(tabIndex: 3));
                break;
              case 5:
                final isOwner = order!.applicantId == user.id;
                final page = isOwner ? PostMysteryScreen(tabIndex: 3) : DoMysteryScreen(tabIndex: 3);
                _pushPage(page);
              case 7:
              case 8:
              // 接单者取消任务
                final res = await Future.wait([
                  MysteryPayment.fetchPaymentDetails(orderId: order!.id),
                  Cancellation.fetchByOrderId(orderId: order.id)
                ]);
                final payment = res[0] as MysteryPayment;
                final cancellation = res[1] as Cancellation;

                _pushPage(CancelledMysteryScreen(
                    order: order,
                    payment: payment,
                    cancellation: cancellation,
                    userId: user.id!));
                // CancelledMysteryScreen()
                // 发单者取消任务
                break;
              case 11:
              // 任务提醒
                _pushPage(DoMysteryScreen(tabIndex: 2));
                break;
            //未完成待回应
              case 10:
              case 12:

                final res = await Future.wait([
                  MysteryDebateApi.getDebate(orderId: order!.id),
                  MysteryApi.getDealById(id: order.mysteryId),
                  MysteryPayment.fetchPaymentDetails(orderId: order.id)
                ]);

                final notCompleted = res[0] as MysteryNotComplete;
                final deal = res[1] as MysteryDeal;
                final payment = res[2] as MysteryPayment?;
                if (payment == null) break;
                final isOwner = order.owner!.id == user.id;
                final replyPage = await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
                  order: order,
                  partner: isOwner ? order.applicant! : order.owner!,
                  notCompleted: notCompleted,
                  isOwner: isOwner,
                  deal: deal,
                  payment: payment,
                );
                _pushPage(replyPage);
                break;

              case 16:
                break;

            }
            widget.onRead?.call(
              order != null
                  ? await DealNotification.read(
                  dealId: notification.order!.id,
                  noticeId: notification.noticeId,
                  mystery: true
              )
                  : await DealNotification.read(
                  id: notification.id,
                  mystery: true
              ),
            );
            notification.readAt = DateTime.now();
            setState(() {});
          },
          child: Stack(
            children: [
              LayoutBox(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Text(
                                notification.text.get(AppLocalization.currentLocale!),
                                style: const TextStyle(
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            timeAgoDisplay(notification.createdAt),
                            style: const TextStyle(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (hasImage)
                            Container(
                              height: 50,
                              width: 50,
                              margin: const EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: appNetworkImage(
                                    order!.thumbUrls.isEmpty
                                        ? order.imageUrls[0].toString()
                                        : order.thumbUrls[0].toString(),
                                  ),
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColor.paragraph.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                            ),
                          if (order != null)
                            Expanded(
                              child: Text(
                                order.mysteryTitle!,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 12,
                                ),
                              ),
                            )
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              /// Unread dot
              if (notification.readAt == null)
                Positioned(
                  left: 3,
                  top: 3,
                  child: Container(
                    height: 8,
                    width: 8,
                    decoration: BoxDecoration(
                      color: AppColor.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
            ],
          ),
        ),
      );
    }else{
      final notification = mNotification.notification as SystemNotification;
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: GestureDetector(
          onTap: () async {
          },
          child: Stack(
            children: [
              LayoutBox(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: Text(
                                notification.title,
                                style: const TextStyle(
                                  fontSize: 17,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            timeAgoDisplay(notification.createdAt),
                            style: const TextStyle(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Expanded(
                            child: Text(
                              notification.notice,
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 12,
                              ),
                            ),
                          )

                        ],
                      ),
                    ],
                  ),
                ),
              ),

              /// Unread dot
              if (notification.readAt == null)
                Positioned(
                  left: 3,
                  top: 3,
                  child: Container(
                    height: 8,
                    width: 8,
                    decoration: BoxDecoration(
                      color: AppColor.secondary,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
            ],
          ),
        ),
      );
    }

  }

  void _pushPage(Widget page){
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  Future<void> handleDeal(BuildContext context, DealNotification notification, User user) async{
    // TODO update to identify with noticeId instead, current logic is difficult to read
    if (!(notification.noticeId == 9 || notification.noticeId == 13)) {
      if (notification.order != null) {
        context.loaderOverlay.show();
        // check for unpublished review
        Review? review = await Order.getReview(recipientId: user.id!, dealId: notification.order!.id);
        if ((notification.order?.acceptStatusId == 29 || notification.order?.statusId == 18) && !(review?.published ?? true)) {
          Partner doer = notification.order!.finalApplicant!;
          Partner dealer = notification.order!.owner!;
          bool isOwner = user.id == dealer.id;
          if (!context.mounted) return;
          context.loaderOverlay.hide();
          genericDialog(
            context: context,
            title: L10n.of(context)!.reviewFirst,
            msg: L10n.of(context)!.checkAfterReview,
            buttonText: L10n.of(context)!.goToReview,
            onDismissed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ReviewScreen(
                    order: notification.order!,
                    partner: isOwner ? doer : dealer,
                    payment: notification.order!.payment,
                    isOwner: isOwner,
                  ),
                ),
              );
            },
          );
        } else {
          // non-review case
          if (notification.noticeId == 6 && !applied(notification.order?.applicantsId, user.id)) {
            AppToast.alert(L10n.of(context)!.canceledApply);
          }
          if (!context.mounted) return;
          if (notification.order?.verify == VerifyStatus.warning || notification.order?.verify == VerifyStatus.checking) {
            await Order.getDeclinedDetails(id: notification.order!.id).then((details) {
              context.loaderOverlay.hide();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ClosedDealScreen(
                    order: notification.order!,
                    declinedDetails: details,
                  ),
                ),
              );
            });
          } else {
            Widget page = await pagePresetByStatus(
              order: notification.order!,
              user: user,
              cancelId: notification.cancelId,
              context: context,
            );
            if (!context.mounted) return;
            context.loaderOverlay.hide();
            if (page is! Container) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => page,
                ),
              );
            }
          }
        }
      } else {
        // User status case
        context.loaderOverlay.show();
        Map<String, dynamic> resData = await user.fetchDeclinedDetails();
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserInactiveScreen(
              details: resData['declined'],
            ),
          ),
        );
        context.loaderOverlay.hide();
      }
    } else {
      // Go to homepage case
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const DealAppLayout(index: 0),
        ),
            (route) => false,
      );
    }

    /// To pass the updated number of notifications to bottom nav and app bar
    widget.onRead?.call(
      notification.order != null
          ? await DealNotification.read(
        dealId: notification.order!.id,
        noticeId: notification.noticeId,
      )
          : await DealNotification.read(
        id: notification.id,
      ),
    );
    notification.readAt = DateTime.now();
    setState(() {});
  }
}
