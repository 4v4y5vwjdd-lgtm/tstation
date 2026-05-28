import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_payment.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../widgets/layout_box.dart';
import '../../order/apis/mystery_order_api.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../order/widgets/titled_form_field.dart';
import '../deal_record/post_mystery_screen.dart';
import 'mystery_review_screen.dart';

class MysteryFinishScreen extends StatefulWidget {
  final int id;
  const MysteryFinishScreen({super.key, required this.id});

  @override
  State<MysteryFinishScreen> createState() => _MysteryFinishScreenState();
}

class _MysteryFinishScreenState extends State<MysteryFinishScreen> {
  final _keyboardController = KeyboardDetectionController();
  List<File>? _selectedFiles; // 用来接收 PhotoFormField 选中的文件
  final TextEditingController _controller = TextEditingController();
  bool _isImageLoading = true;
  final GlobalKey _formKey = GlobalKey<FormState>();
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
          L10n.of(context)!.completedOrder,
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
                  title: L10n.of(context)!.completedOrder,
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
                        final image = _selectedFiles?.firstOrNull;
                        if (!(_formKey.currentState as FormState).validate()) return;
                        final order = await MysteryOrderApi.getOrderById(orderId: widget.id);
                        if(order.orderStatus == MysteryOrderStatus.executing.id){
                          final updated = await MysteryOrderApi.finished(
                              orderId: widget.id,
                              completedRemark: _controller.text,
                              image: image != null ? base64Encode(image.readAsBytesSync()) : null
                          );
                          if (!context.mounted) return;
                          final orderAfter = updated ?? await MysteryOrderApi.getOrderById(orderId: widget.id);
                          if (!context.mounted) return;
                          if (orderAfter.orderStatus == MysteryOrderStatus.rate.id) {
                            final MysteryPayment? payment =
                            await MysteryPayment.fetchPaymentDetails(orderId: orderAfter.id);
                            if (!context.mounted) return;
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => MysteryReviewScreen(
                                  order: orderAfter,
                                  partner: orderAfter.applicant!,
                                  payment: payment,
                                  isOwner: true,
                                ),
                              ),
                                  (route) => route.isFirst,
                            );
                          } else {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) =>
                                const PostMysteryScreen(tabIndex: 2),
                              ),
                                  (route) => route.isFirst,
                            );
                          }
                        }else if(order.orderStatus == MysteryOrderStatus.rate.id){
                          if(!context.mounted)return ;
                          genericDialog(
                            context: context,
                            title: L10n.of(context)!.cannotFinishDeal,
                            msg: L10n.of(context)!.doerFinished,
                            buttonText: L10n.of(context)!.confirm,
                            onDismissed: () async {
                              if (!context.mounted) return;
                              final fresh = await MysteryOrderApi.getOrderById(orderId: widget.id);
                              final MysteryPayment? payment =
                              await MysteryPayment.fetchPaymentDetails(orderId: fresh.id);
                              if (!context.mounted) return;
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => MysteryReviewScreen(
                                    order: fresh,
                                    partner: fresh.applicant!,
                                    payment: payment,
                                    isOwner: true,
                                  ),
                                ),
                                    (route) => route.isFirst,
                              );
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
    );
  }
}
