import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:keyboard_detection/keyboard_detection.dart';

import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/payment.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../widgets/layout_box.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../order/widgets/titled_form_field.dart';
import 'do_deal_records_screen.dart';
import '../../jury/jury_dispute_entry.dart';
import 'review_screen.dart';
import 'static_records/cancelled_deal_screen.dart';

class DoerFinishScreen extends StatefulWidget {
  final int id;
  const DoerFinishScreen({super.key, required this.id});

  @override
  State<DoerFinishScreen> createState() => _DoerFinishScreenState();
}

class _DoerFinishScreenState extends State<DoerFinishScreen> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _formKey = GlobalKey<FormState>();
  bool _isImageLoading = true;
  final _keyboardController = KeyboardDetectionController();
  List<File>? _selectedFiles; // 用来接收 PhotoFormField 选中的文件

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
          L10n.of(context)!.completeDeal,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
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
                  title: L10n.of(context)!.completeDeal,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TitledTextFormField(
                          title: Text(
                            L10n.of(context)!.canAddPhoto,
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColor.title,
                            ),
                          ),
                          field: PhotoFormField(
                            keyboardController: _keyboardController,
                            thumbnails:  null,
                            initialValues:  null,
                            boxWidth: 120,
                            boxHeight: 120,
                            capacity: 1,
                            onChanged: (images) => _selectedFiles = images,
                            onLoaded: (isLoading) {
                              setState(() {
                                _isImageLoading = isLoading;
                              });
                            },
                          ),
                          padding: EdgeInsets.zero,
                        ),
                        const SizedBox(
                          height: 18,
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
                            autovalidateMode: AutovalidateMode.onUserInteraction,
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
                              if (value == null || value.isEmpty) {
                                return L10n.of(context)!.noCommentException;
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                    child: FloatingActionButton.extended(
                      // Disable scaling animation
                      heroTag: null,
                      elevation: 0,
                      highlightElevation: 0,
                      backgroundColor: AppColor.primary.withOpacity(0.9),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      label: Text(
                        L10n.of(context)!.confirmSubmit,
                        style: const TextStyle(color: Colors.white),
                      ),
                      onPressed: () async {
                        if (!(_formKey.currentState as FormState).validate()) return;
                        await Order.getDealById(
                          context: context,
                          ids: widget.id,
                        ).then((deal) async {
                          if ((deal as Order).acceptStatusId == 32) {
                            NotCompleted? notCompleted = await Order.fetchNotCompleted(id: deal.id);
                            if (!context.mounted) return;
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotFinishDeal,
                              msg: L10n.of(context)!.dealerNotComplete,
                              buttonText: L10n.of(context)!.goToReply,
                              onDismissed: () async {
                                final page = await JuryDisputeEntry.buildDealReplyOrJuryProgress(
                                  order: deal,
                                  partner: deal.owner!,
                                  payment: deal.payment,
                                  isOwner: false,
                                  notCompleted: notCompleted!,
                                );
                                if (!context.mounted) return;
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(builder: (_) => page),
                                );
                              },
                            );
                          } else if (deal.statusId == 12 || deal.statusId == 17) {
                            Cancellation? cancellation =
                            await Cancellation.fetchById(id: deal.cancelRecord!.last['id']);
                            if (!context.mounted) return;
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotFinishDeal,
                              msg: L10n.of(context)!.partnerCancelled,
                              buttonText: L10n.of(context)!.checkNow,
                              onDismissed: () async {
                                final User user = GetIt.instance.get<User>();
                                Payment? payment = await Payment.fetchPaymentDetails(
                                  dealId: deal.id,
                                  doerId: user.id!,
                                );
                                if (!context.mounted) return;
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => CancelledDealScreen(
                                      order: deal,
                                      payment: payment,
                                      cancellation: cancellation!,
                                      userId: user.id!,
                                    ),
                                  ),
                                );
                              },
                            );
                          } else if (deal.statusId == 15) {
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotFinishDeal,
                              msg: L10n.of(context)!.dealerConfirmed,
                              buttonText: L10n.of(context)!.goToReview,
                              onDismissed: () async {
                                final dynamic fresh = await Order.getDealById(
                                  context: context,
                                  ids: deal.id,
                                );
                                if (!context.mounted) return;
                                final order =
                                fresh is Order ? fresh : deal as Order;
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => ReviewScreen(
                                      order: order,
                                      partner: order.owner!,
                                      payment: order.payment ?? deal.payment,
                                      isOwner: false,
                                    ),
                                  ),
                                );
                              },
                            );
                          } else {
                            final image = _selectedFiles?.firstOrNull;
                            await Order.doerFinishDeal(
                              id: widget.id,
                              image: image != null ? base64Encode(image.readAsBytesSync()) : null,
                              remarks: _controller.text,
                            ).then((value) {
                              if (!context.mounted) return;
                              // 清掉详情等中间页，只保留根路由再打开接任务列表，返回不进旧详情。
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const DoDealRecordsScreen(tabIndex: 2),
                                ),
                                    (route) => route.isFirst,
                              );
                            });
                          }
                        });
                      },
                    ),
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
