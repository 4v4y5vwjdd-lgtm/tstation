import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/review.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/screen/view_order_screen.dart';
import '../../widgets/deal_record.dart';
import '../../widgets/rating_bar.dart';
import '../partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class CompletedDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Partner? redirectTarget;
  final Review? review;
  final Payment? payment;
  final bool enablePaymentDetails;
  final bool isOwner;
  const CompletedDealScreen({
    super.key,
    required this.order,
    required this.partner,
    this.redirectTarget,
    required this.review,
    required this.payment,
    this.enablePaymentDetails = true,
    required this.isOwner,
  });

  @override
  State<CompletedDealScreen> createState() => _CompletedDealScreenState();
}

class _CompletedDealScreenState extends State<CompletedDealScreen> {
  List<String> ratingTexts = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      List criteria = [];

      if (widget.isOwner) {
        criteria = (await Review.getCriteria(context))['do']!;
      } else {
        criteria = (await Review.getCriteria(context))['post']!;
      }
      for (var c in criteria) {
        ratingTexts.add(
          Translation.fromFieldName('name', c).get(AppLocalization.currentLocale!),
        );
      }
      setState(() {});
      if (context.mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    bool isOwner = user.id == widget.order.ownerId;
    bool isPartnerOwner = widget.partner.id == widget.order.ownerId;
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
          !widget.enablePaymentDetails
              ? isPartnerOwner
                  ? L10n.of(context)!.postRatings
                  : L10n.of(context)!.doRatings
              : isOwner
                  ? L10n.of(context)!.postRatings
                  : L10n.of(context)!.doRatings,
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
                              L10n.of(context)!.completedDeal,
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
                                  '${L10n.of(context)!.transactionNumber}: ${widget.order.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${L10n.of(context)!.createdAt}: ${localTimezone(widget.order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                if (widget.enablePaymentDetails) ...[
                                  Text(
                                    '${isOwner ? L10n.of(context)!.paymentNumber : L10n.of(context)!.receiveNumber}: ${widget.payment?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '${L10n.of(context)!.paymentMethod}: ${widget.payment?.paymentMethod ?? ''}'
                                        : '${L10n.of(context)!.receiveMethod}: ${widget.payment?.receiveMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '${L10n.of(context)!.paymentTime}: ${widget.payment?.paymentTime ?? ''}'
                                        : '${L10n.of(context)!.receiveTime}: ${widget.payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${isOwner ? L10n.of(context)!.finishTime : L10n.of(context)!.finishTime}: ${widget.payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    '${L10n.of(context)!.startTime}: ${widget.payment?.paymentTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.finishTime}: ${widget.payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                                Text(
                                  '${L10n.of(context)!.confirmTime}: ${widget.payment?.confirmTime ?? ''}',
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
                          order: widget.order,
                          disableDate: true,
                          onTap: () async {
                            if ((await Connectivity().checkConnectivity()) != ConnectivityResult.none &&
                                context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                    order: widget.order,
                                  ),
                                ),
                              );
                            } else {
                              AppToast.alert(L10n.of(context)!.noConnection);
                            }
                          },
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  width: MediaQuery.of(context).size.width,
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
                              L10n.of(context)!.receivedRatings,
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
                      widget.review?.rating == null
                          ? SizedBox(
                              height: 200,
                              child: Center(
                                child: Text(
                                  isOwner
                                      ? '${L10n.of(context)!.waitFor}${L10n.of(context)!.doerReview}...'
                                      : '${L10n.of(context)!.waitFor}${L10n.of(context)!.dealerReview}...',
                                  style: TextStyle(color: AppColor.primary),
                                ),
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(10.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Image.asset(
                                          widget.review?.rating == 'good'
                                              ? 'assets/images/btn/king.png'
                                              : widget.review?.rating == 'mid'
                                                  ? 'assets/images/btn/pro.png'
                                                  : 'assets/images/btn/new.png',
                                          height: 35,
                                        ),
                                        Text(
                                          widget.review?.rating == 'good'
                                              ? L10n.of(context)!.good
                                              : widget.review?.rating == 'mid'
                                                  ? L10n.of(context)!.mid
                                                  : L10n.of(context)!.bad,
                                          style: TextStyle(
                                            color: AppColor.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          !widget.enablePaymentDetails
                                              ? isPartnerOwner
                                                  ? '${L10n.of(context)!.doer}: '
                                                  : '${L10n.of(context)!.dealer}: '
                                              : isOwner
                                                  ? '${L10n.of(context)!.doer}: '
                                                  : '${L10n.of(context)!.dealer}: ',
                                          style: TextStyle(
                                            color: AppColor.primary,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 5,
                                        ),
                                        SizedBox(
                                          height: 26,
                                          child: OutlinedButton(
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => PartnerDetailsScreen(
                                                      partner: widget.redirectTarget ?? widget.partner),
                                                ),
                                              );
                                            },
                                            style: OutlinedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                                minimumSize: const Size(0, 0),
                                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                side: BorderSide(
                                                  color: AppColor.primary,
                                                )),
                                            child: Text(
                                              widget.redirectTarget?.username ?? widget.partner.username,
                                              style: TextStyle(
                                                color: AppColor.primary,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${L10n.of(context)!.rComment}: ',
                                          style: TextStyle(
                                            color: AppColor.primary,
                                            fontSize: 13,
                                          ),
                                          strutStyle: const StrutStyle(
                                            height: 1.5,
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 5,
                                        ),
                                        Container(
                                          constraints: BoxConstraints(
                                            maxWidth: MediaQuery.of(context).size.width * 0.45,
                                          ),
                                          child: GestureDetector(
                                            onTap: () {
                                              Dialogs.materialDialog(
                                                context: context,
                                                customView: Padding(
                                                  padding: const EdgeInsets.fromLTRB(15, 20, 15, 0),
                                                  child: Column(
                                                    children: [
                                                      Text(
                                                        L10n.of(context)!.rComment,
                                                        style: TextStyle(
                                                          color: AppColor.primary,
                                                          fontSize: 18,
                                                        ),
                                                      ),
                                                      Divider(
                                                        thickness: 1.2,
                                                        color: AppColor.secondary,
                                                      ),
                                                      const SizedBox(
                                                        height: 10,
                                                      ),
                                                      Text(widget.review?.description ?? L10n.of(context)!.noRComment),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              widget.review?.description ?? L10n.of(context)!.noRComment,
                                              style: TextStyle(
                                                color: AppColor.paragraph,
                                                fontSize: 13,
                                              ),
                                              maxLines: 5,
                                              overflow: TextOverflow.ellipsis,
                                              strutStyle: const StrutStyle(
                                                height: 1.5,
                                              ),
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  for (int i = 0; i < (widget.review?.criteria! ?? []).length; i++)
                                    ratingTexts.isNotEmpty
                                        ? Padding(
                                            padding: const EdgeInsets.only(left: 12.0),
                                            child: TextRatingBar(
                                              center: false,
                                              text: ratingTexts[i],
                                              initialValue: widget.review?.criteria![i].toString(),
                                              appendText: widget.review?.criteria![i].toStringAsFixed(1),
                                            ),
                                          )
                                        : const SizedBox(
                                            height: 35,
                                          ),
                                ],
                              ),
                            )
                    ],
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
