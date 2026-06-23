import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/common.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../widgets/layout_box.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_deal_record.dart';

GetIt _getIt = GetIt.instance;

enum ReportType {
  deal,
  user,
  mystery
}

class ReportScreen extends StatefulWidget {
  final Order? order;
  final Partner? partner;
  final MysteryDeal? mystery;
  final ReportType type;
  const ReportScreen({
    super.key,
    this.order,
    this.partner,
    this.mystery,
    required this.type,
  });

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final User user = _getIt.get<User>();
  final TextEditingController _controller = TextEditingController();
  bool validateReason = true;
  final GlobalKey _formKey = GlobalKey<FormState>();

  List<String> reasonText = [];
  List<int> reasonId = [];
  late List<bool> selectedReason =
  List.generate(reasonText.length, (index) => false);
  List<int> selectedReasonIds = [];

  late DateTime _startTime;
  final Duration minimumTime = const Duration(milliseconds: 700);
  late Future<void> future;

  List<File>? _selectedImages;

  late final InfoPopupController _popupController;

  Future<void> fetchReasons() async {
    setState(() {
      _startTime = DateTime.now();
    });
    reasonText.clear();
    reasonId.clear();
    for (var reason in (widget.type == ReportType.user && mounted
        ? await Partner.getReportReason(context)
        : await Order.getReportReason())) {
      reasonText.add(
        Translation.fromFieldName('name', reason)
            .get(AppLocalization.currentLocale!),
      );
      reasonId.add(reason['id']);
    }
    final elapsedTime = DateTime.now().difference(_startTime);
    final remainingTime = minimumTime - elapsedTime;
    if (remainingTime.isNegative) {
      return;
    } else {
      await Future.delayed(remainingTime);
      return;
    }
  }

  @override
  void initState() {
    future = fetchReasons();
    super.initState();
  }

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
          L10n.of(context)!.report,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  widget.type == ReportType.user
                      ? LayoutBox(
                    title: L10n.of(context)!.userInfo,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.28,
                            child: CircleAvatar(
                              radius: 42.0,
                              backgroundImage:
                              appNetworkImage(widget.partner!.avatar),
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text('${L10n.of(context)!.username}: '),
                                  Text(
                                    widget.partner!.username,
                                    style: TextStyle(
                                      color: AppColor.primary,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.registerDate}: ',
                                    style: const TextStyle(
                                        color: Colors.black),
                                    strutStyle: const StrutStyle(
                                      height: 1.4,
                                    ),
                                  ),
                                  Text(
                                    DateFormat('yyyy-MM-dd')
                                        .format(DateTime.parse(
                                        widget.partner!.registerDate))
                                        .toString(),
                                    style:
                                    TextStyle(color: AppColor.primary),
                                    strutStyle: const StrutStyle(
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              widget.partner!.description == null ||
                                  (widget.partner!.description
                                      ?.isEmpty ??
                                      true)
                                  ? Container()
                                  : InfoPopupWidget(
                                onControllerCreated: (controller) {
                                  setState(() {
                                    _popupController = controller;
                                  });
                                },
                                contentOffset: Offset(
                                  -MediaQuery.of(context).size.width *
                                      0.1,
                                  3,
                                ),
                                indicatorOffset: Offset(
                                  -MediaQuery.of(context).size.width *
                                      0.165,
                                  3,
                                ),
                                dismissTriggerBehavior:
                                PopupDismissTriggerBehavior
                                    .manuel,
                                customContent: () => Container(
                                  width: MediaQuery.of(context)
                                      .size
                                      .width *
                                      0.9,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius:
                                    BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Text(
                                      widget.partner!.description!),
                                ),
                                arrowTheme: InfoPopupArrowTheme(
                                  color: AppColor.primary,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    _popupController.isShowing
                                        ? _popupController
                                        .dismissInfoPopup()
                                        : _popupController.show();
                                  },
                                  child: SizedBox(
                                    width: 200,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            widget.partner!
                                                .description!,
                                            maxLines: 1,
                                            overflow:
                                            TextOverflow.fade,
                                            softWrap: false,
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_drop_down,
                                          color: AppColor.primary,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                      : widget.type == ReportType.deal ?LayoutBox(
                    title: L10n.of(context)!.dealDetail,
                    child: DealRecord(
                      order: widget.order!,
                      showBorder: false,
                      disableDate: true,
                    ),
                  ) : LayoutBox(
                    title: L10n.of(context)!.dealDetail,
                    child: MysteryDealRecord(
                      deal: widget.mystery!,
                      showBorder: false,
                      disableDate: true,
                    ),
                  ) ,
                  const SizedBox(
                    height: 10,
                  ),
                  LayoutBox(
                    title: L10n.of(context)!.report,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            L10n.of(context)!.reportReason,
                            style: TextStyle(
                              color: AppColor.title,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          FutureBuilder(
                            future: future,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.done) {
                                return AlignedGridView.count(
                                  primary: false,
                                  shrinkWrap: true,
                                  padding: EdgeInsets.zero,
                                  itemCount: reasonText.length,
                                  crossAxisCount: 3,
                                  itemBuilder: (context, index) {
                                    return Container(
                                      margin: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        color: selectedReason[index]
                                            ? AppColor.primary
                                            : Colors.white,
                                        border: Border.all(
                                          color: validateReason
                                              ? AppColor.primary
                                              : AppColor.error,
                                          width: validateReason ? 1 : 1.5,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.all(8),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            validateReason = true;
                                            if (selectedReason[index]) {
                                              selectedReasonIds
                                                  .remove(reasonId[index]);
                                            } else {
                                              selectedReasonIds
                                                  .add(reasonId[index]);
                                            }
                                            selectedReason[index] =
                                            !selectedReason[index];
                                          });
                                        },
                                        child: Text(
                                          reasonText[index],
                                          style: TextStyle(
                                            color: selectedReason[index]
                                                ? Colors.white
                                                : AppColor.primary,
                                            fontSize: 14,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              } else {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                            },
                          ),
                          validateReason
                              ? Container()
                              : Padding(
                            padding:
                            const EdgeInsets.only(bottom: 8.0, left: 8),
                            child: Text(
                              L10n.of(context)!.selectReasonException,
                              style: const TextStyle(
                                color: Color.fromARGB(255, 212, 58, 47),
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            children: [
                              Text(
                                L10n.of(context)!.reportEvident,
                                style: TextStyle(
                                  color: AppColor.title,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(
                                width: 5,
                              ),
                              Text(
                                L10n.of(context)!.dragTip,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          PhotoFormField(
                            boxWidth: 120,
                            boxHeight: 120,
                            onChanged: (images) => _selectedImages = images,
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Text(
                            L10n.of(context)!.detailComment,
                            style: TextStyle(
                              color: AppColor.title,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          Form(
                            key: _formKey,
                            child: TextFormField(
                              maxLength: 500,
                              controller: _controller,
                              autovalidateMode:
                              AutovalidateMode.onUserInteraction,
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
                                hintText: L10n.of(context)!.comment,
                                hintStyle: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph.withOpacity(0.8),
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 14,
                              ),
                              minLines: 5,
                              validator: (String? value) {
                                if (value == null ||
                                    value.isEmpty ||
                                    value.length < 10) {
                                  return L10n.of(context)!.commentLimit;
                                }
                                return null;
                              },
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
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                        label: Text(
                          L10n.of(context)!.submit,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () async {
                          closeKeyboard();
                          setState(() {
                            validateReason = selectedReason.contains(true);
                          });
                          if (!((_formKey.currentState as FormState)
                              .validate())) {
                            return;
                          }
                          if (!validateReason) {
                            return;
                          }
                          if (widget.order != null) {
                            captchaDialog(
                              context: context,
                              onConfirm: () async {
                                context.loaderOverlay.show();
                                await Order.reportDeal(
                                  id: widget.order!.id,
                                  userId: user.isLoggedIn ? user.id : null,
                                  comment: _controller.text,
                                  reasons: selectedReasonIds,
                                  images: _selectedImages
                                      ?.map((e) =>
                                      base64Encode((e.readAsBytesSync())))
                                      .toList(),
                                ).then((success) {
                                  Navigator.of(context).pop();
                                  if (success) {
                                    genericDialog(
                                      context: context,
                                      title: L10n.of(context)!.reportSubmitted,
                                      msg: L10n.of(context)!.reportTip,
                                    );
                                  }
                                  context.loaderOverlay.hide();
                                });
                              },
                            );
                          }else if(widget.mystery != null){
                            captchaDialog(
                              context: context,
                              onConfirm: () async {
                                context.loaderOverlay.show();
                                await MysteryApi.reportMystery(
                                  id: widget.mystery!.id,
                                  userId: user.isLoggedIn ? user.id : null,
                                  comment: _controller.text,
                                  reasons: selectedReasonIds,
                                  images: _selectedImages
                                      ?.map((e) =>
                                      base64Encode((e.readAsBytesSync())))
                                      .toList(),
                                ).then((success) {
                                  if(!context.mounted) return;
                                  Navigator.of(context).pop();
                                  if (success) {
                                    genericDialog(
                                      context: context,
                                      title: L10n.of(context)!.reportSubmitted,
                                      msg: L10n.of(context)!.reportTip,
                                    );
                                  }
                                  context.loaderOverlay.hide();
                                });
                              },
                            );
                          }
                          else if (widget.partner != null) {
                            captchaDialog(
                              context: context,
                              onConfirm: () async {
                                context.loaderOverlay.show();
                                await Partner.reportUser(
                                  context,
                                  id: widget.partner!.id,
                                  comment: _controller.text,
                                  reasons: selectedReasonIds,
                                  images: _selectedImages
                                      ?.map((e) =>
                                      base64Encode((e.readAsBytesSync())))
                                      .toList(),
                                ).then((success) {
                                  Navigator.of(context).pop();
                                  if (success) {
                                    genericDialog(
                                      context: context,
                                      title: L10n.of(context)!.reportSubmitted,
                                      msg: L10n.of(context)!.reportTip,
                                    );
                                  }
                                  context.loaderOverlay.hide();
                                });
                              },
                            );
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
