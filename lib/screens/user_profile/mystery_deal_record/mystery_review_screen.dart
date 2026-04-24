import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/horizontal_icon_text_button.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/mystery_details_box.dart';
import '../../jury/jury_party_progress_entry.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/partner_details_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import '../widgets/mystery_order_detail_card.dart';
import '../widgets/rating_bar.dart';

GetIt _getIt = GetIt.instance;

class MysteryReviewScreen extends StatefulWidget {
  final MysteryOrder order;
  final Partner partner;
  final MysteryPayment? payment;
  final bool isOwner;
  const MysteryReviewScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.payment,
    required this.isOwner,
  });

  @override
  State<MysteryReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<MysteryReviewScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _good = true;
  bool _mid = false;
  bool _bad = false;
  final GlobalKey<FormState> _formKey = GlobalKey();
  bool validate = true;
  List<double?> ratings = List<double?>.filled(4, null);
  List<String> ratingTexts = [];
  final User _user = _getIt.get<User>();

  void validateRating() {
    if (ratings.where((element) => element == null).toList().isNotEmpty) {
      setState(() {
        validate = false;
      });
      return;
    }
    setState(() {
      validate = true;
    });
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      List criteria = [];

      if (!widget.isOwner) {
        criteria = Review.criteriaNames!['do']!;
      } else {
        criteria = Review.criteriaNames!['post']!;
      }
      for (var c in criteria) {
        ratingTexts.add(
          Translation.fromFieldName('name', c).get(AppLocalization.currentLocale!),
        );
      }
      if (mounted) setState(() {});
      if (mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        /*Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => widget.isOwner ? const PostMysteryScreen(tabIndex: 3) : const DoMysteryScreen(tabIndex: 3),
          ),
        );*/
        // Navigator.of(context).pop();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              /*Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) {
                  return widget.isOwner ? const PostMysteryScreen(tabIndex: 3) : const DoMysteryScreen(tabIndex: 3);
                }),
              );*/
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            L10n.of(context)!.orderInfo,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: SafeArea(child: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  JuryPartyProgressEntry.mystery(mysteryOrderId: widget.order.id),
                  LayoutBox(
                    title: L10n.of(context)!.pRate,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.orderNumber}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        widget.payment?.orderId ?? '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                        softWrap: true,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 5,
                                ),
                                if (!widget.isOwner) ...[
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.paymentNumber}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          widget.payment?.paymentId ?? '',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                          softWrap: true,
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
                                      Text(
                                        '${L10n.of(context)!.paymentMethod}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          widget.payment?.paymentMethod ?? '',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                          ),
                                          softWrap: true,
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
                                      Text(
                                        '${L10n.of(context)!.paymentTime}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          localTimezone(widget.payment?.paidAt) ?? widget.payment?.paymentTime ?? '',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                ],
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.startTime}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        localTimezone(widget.order.createdAt) ?? '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                        softWrap: true,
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
                                    Text(
                                      '${L10n.of(context)!.finishTime}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        localTimezone(widget.order.completedAt) ?? '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                        softWrap: true,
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
                                    Text(
                                      '${L10n.of(context)!.confirmTime}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Expanded(
                                      child: Text(
                                        // TODO 待确认时间
                                        localTimezone(widget.order.createdAt) ?? '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                        softWrap: true,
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
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  /*LayoutBox(
                    title: widget.order.isMystery ? L10n.of(context)!.mysteryDetail :
                    L10n.of(context)!.serviceDetail,
                    child: MysteryOrderDetailCard(
                      order: widget.order,
                      isPublisher: widget.order.owner?.id == _user.id,
                    ),
                  ),*/
                  MysteryDetailsBox(order: widget.order, isOwner: widget.isOwner),
                  const SizedBox(
                    height: 10,
                  ),
                  LayoutBox(
                    title: '${L10n.of(context)!.rate}${widget.isOwner ? L10n.of(context)!.dealer : L10n.of(context)!.doer}',
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 5, 0, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 8, 3),
                            child: TextButton(
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                minimumSize: Size.zero,
                              ),
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => PartnerDetailsScreen(partner: widget.partner),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.person_sharp,
                                    color: Colors.black,
                                    size: 20,
                                  ),
                                  const SizedBox(
                                    width: 2,
                                  ),
                                  Text(
                                    widget.partner.username,
                                    style: TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 14,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                          Form(
                            key: _formKey,
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: validate ? Colors.transparent : const Color.fromARGB(255, 212, 58, 47),
                                ),
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Column(
                                children: [
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 65,
                                          child: Text(
                                            L10n.of(context)!.overallRating,
                                            style: TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        HorizontalIconTextButton(
                                          text: L10n.of(context)!.good,
                                          isSelected: _good,
                                          onTap: () {
                                            setState(() {
                                              _good = true;
                                              _mid = false;
                                              _bad = false;
                                            });
                                          },
                                        ),
                                        const SizedBox(
                                          width: 8,
                                        ),
                                        HorizontalIconTextButton(
                                          text: L10n.of(context)!.mid,
                                          isSelected: _mid,
                                          onTap: () {
                                            setState(() {
                                              _good = false;
                                              _mid = true;
                                              _bad = false;
                                            });
                                          },
                                        ),
                                        const SizedBox(
                                          width: 8,
                                        ),
                                        HorizontalIconTextButton(
                                          text: L10n.of(context)!.bad,
                                          isSelected: _bad,
                                          onTap: () {
                                            setState(() {
                                              _good = false;
                                              _mid = false;
                                              _bad = true;
                                            });
                                          },
                                        ),
                                        const SizedBox(
                                          width: 8,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  for (var text in ratingTexts)
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 9.0, horizontal: 8),
                                      child: TextRatingBar(
                                        text: text,
                                        onChanged: (value) {
                                          setState(() {
                                            validate = true;
                                            ratings[ratingTexts.indexOf(text)] = value;
                                          });
                                        },
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          !validate
                              ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Text(
                              L10n.of(context)!.selectRatingException,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color.fromARGB(255, 212, 58, 47),
                              ),
                            ),
                          )
                              : Container(),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: TextFormField(
                              maxLength: 500,
                              controller: _controller,
                              onChanged: (_) => setState(() {
                                // to update the counterText
                              }),
                              maxLines: 5,
                              keyboardType: TextInputType.multiline,
                              decoration: OlDealInputDecoration(
                                counterText: '${_controller.text.length} / 500',
                                counterStyle: TextStyle(
                                  color: AppColor.paragraph,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0,
                                  horizontal: 10.0,
                                ),
                                hintText: L10n.of(context)!.writeComment,
                                hintStyle: const TextStyle(
                                  fontSize: 15,
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                              ),
                              minLines: 5,
                              validator: (String? value) => null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  SizedBox(
                    width: 300,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: FloatingActionButton.extended(
                        // Disable scaling animation
                        heroTag: null,
                        elevation: 0,
                        highlightElevation: 0,
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                        label: Text(
                          L10n.of(context)!.submit,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () async {
                          validateRating();
                          if (!validate || !_formKey.currentState!.validate()) {
                            return;
                          }
                          String ratingLevel = _good ? 'good' : (_mid ? 'mid' : 'bad');

                          context.loaderOverlay.show();
                          try {
                            var res = await Api().post(
                              path: '/api/review/mystery',
                              payload: {
                                'deal_id': widget.order.id,
                                'recipient_id': widget.partner.id,
                                'reviewer_id': _user.id,
                                'rating': ratingLevel,
                                'criteria1': ratings[0],
                                'criteria2': ratings[1],
                                'criteria3': ratings[2],
                                'criteria4': ratings[3],
                                'des': _controller.text,
                              },
                            );

                            if ((res?.success ?? false) && context.mounted) {
                              if (int.parse(res!.data!['delayDays'].toString()) > 0) {
                                genericDialog(
                                  context: context,
                                  title: L10n.of(context)!.reviewSubmitted,
                                  msg: L10n.of(context)!.reviewPublish,
                                  buttonText: L10n.of(context)!.back,
                                  onDismissed: () {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                        widget.isOwner ? const PostMysteryScreen(tabIndex: 3) : const DoMysteryScreen(tabIndex: 3),
                                      ),
                                    );
                                  },
                                );
                              } else {
                                AppToast.success(L10n.of(context)!.reviewSubmitted);
                                // 先 pop 再 replace 列表页，避免栈里仍留着旧的盲盒记录页，返回时看到未刷新的待评价列表
                                final navigator = Navigator.of(context);
                                navigator.pop(true);
                                navigator.pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    widget.isOwner ? const PostMysteryScreen(tabIndex: 3) : const DoMysteryScreen(tabIndex: 3),
                                  ),
                                );
                              }
                            } else {
                              if (context.mounted) {
                                AppToast.warn(res?.message ?? L10n.of(context)!.networkError);
                              }
                            }
                          } on InternetConnectionException catch (_) {
                            if (context.mounted) {
                              showNoInternetDialog(context: context);
                            }
                          } finally {
                            if (context.mounted) {
                              context.loaderOverlay.hide();
                            }
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )),
      ),
    );
  }
}
