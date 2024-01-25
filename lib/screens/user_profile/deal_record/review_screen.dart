import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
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
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/rating_bar.dart';

import 'do_deal_records_screen.dart';
import 'post_deal_records_screen.dart';

GetIt _getIt = GetIt.instance;

class ReviewScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Payment? payment;
  final bool isOwner;
  const ReviewScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.payment,
    required this.isOwner,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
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
    return CustomWillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) =>
                widget.isOwner ? const PostDealRecordsScreen(tabIndex: 3) : const DoDealRecordsScreen(tabindex: 3),
          ),
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) {
                  return widget.isOwner
                      ? const PostDealRecordsScreen(tabIndex: 3)
                      : const DoDealRecordsScreen(tabindex: 3);
                }),
              );
            },
          ),
          title: Text(
            widget.isOwner ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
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
                                L10n.of(context)!.pRate,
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
                                  Text(
                                    '${widget.isOwner ? L10n.of(context)!.paymentNumber : L10n.of(context)!.receiveNumber}: ${widget.payment?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    widget.isOwner
                                        ? '${L10n.of(context)!.paymentMethod}: ${widget.payment?.paymentMethod ?? ''}'
                                        : '${L10n.of(context)!.receiveMethod}: ${widget.payment?.receiveMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    widget.isOwner
                                        ? '${L10n.of(context)!.paymentTime}: ${widget.payment?.paymentTime ?? ''}'
                                        : '${L10n.of(context)!.receiveTime}: ${widget.payment?.confirmTime}',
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
                                capitalize(L10n.of(context)!.dealDetail),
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
                                '${L10n.of(context)!.rate}${widget.isOwner ? L10n.of(context)!.doer : L10n.of(context)!.dealer} - ${widget.partner.username}',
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  HorizontalIconTextButton(
                                    image: 'assets/images/btn/king.png',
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
                                  HorizontalIconTextButton(
                                    image: 'assets/images/btn/pro.png',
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
                                  HorizontalIconTextButton(
                                    image: 'assets/images/btn/new.png',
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
                                ],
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
                                  child: SizedBox(
                                    height: 146,
                                    width: MediaQuery.of(context).size.width,
                                    child: ListView.builder(
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: ratingTexts.length,
                                      itemBuilder: (context, index) {
                                        return TextRatingBar(
                                          text: ratingTexts[index],
                                          onChanged: (value) {
                                            setState(() {
                                              ratings[index] = value;
                                            });
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ),
                              !validate
                                  ? const Padding(
                                      padding: EdgeInsets.only(top: 10),
                                      child: Text(
                                        '請選擇評分',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: Color.fromARGB(255, 212, 58, 47),
                                        ),
                                      ),
                                    )
                                  : Container(),
                              const SizedBox(
                                height: 10,
                              ),
                              TextFormField(
                                maxLength: 800,
                                controller: _controller,
                                onChanged: (_) => setState(() {
                                  // to update the counterText
                                }),
                                maxLines: 5,
                                keyboardType: TextInputType.multiline,
                                decoration: OlDealInputDecoration(
                                  counterText: '${_controller.text.length} / 800',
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
                            ],
                          ),
                        ),
                      ],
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
                        backgroundColor: AppColor.primary.withOpacity(0.7),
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
                              path: '/api/review',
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
                              if (int.parse(res!.data!['delayDays']) > 0) {
                                reviewSubmittedDialog(
                                  context: context,
                                  days: res.data!['delayDays'],
                                  receipient: widget.isOwner ? L10n.of(context)!.doer : L10n.of(context)!.dealer,
                                  onClosed: () {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => widget.isOwner
                                            ? const PostDealRecordsScreen(tabIndex: 3)
                                            : const DoDealRecordsScreen(tabindex: 3),
                                      ),
                                    );
                                  },
                                );
                              } else {
                                AppToast.success(L10n.of(context)!.reviewSubmitted);
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => widget.isOwner
                                        ? const PostDealRecordsScreen(tabIndex: 3)
                                        : const DoDealRecordsScreen(tabindex: 3),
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
        ),
      ),
    );
  }
}
