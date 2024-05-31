import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:get_it/get_it.dart';
import 'package:hl_image_picker/hl_image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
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
import 'do_deal_records_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';
import 'static_records/cancelled_deal_screen.dart';

class DoerFinishScreen extends StatefulWidget {
  final int id;
  const DoerFinishScreen({super.key, required this.id});

  @override
  State<DoerFinishScreen> createState() => _DoerFinishScreenState();
}

class _DoerFinishScreenState extends State<DoerFinishScreen> {
  File? image;
  final picker = HLImagePicker();
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _formKey = GlobalKey<FormState>();
  void imageUpload(FormFieldState<File> state) async {
    final images = await picker.openPicker(
      pickerOptions: const HLPickerOptions(
        maxSelectedAssets: 1,
        mediaType: MediaType.image,
        enablePreview: true,
      ),
      localized: LocalizedImagePicker(
        doneText: L10n.of(context)!.done,
        maxSelectedAssetsErrorText: L10n.of(context)!.maxPhoto(3),
        okText: 'OK',
        defaultAlbumName: L10n.of(context)!.recent,
      ),
    );

    Directory tempDir = await getTemporaryDirectory();
    String filename = DateTime.timestamp().toString();
    String extension = path.extension(images[0].path).substring(1);
    File imageCopied = File('${tempDir.absolute.path}/$filename.$extension');
    imageCopied.writeAsBytesSync(File(images[0].path).readAsBytesSync());
    File finalImg = await FlutterExifRotation.rotateAndSaveImage(path: imageCopied.path);

    setState(() {
      image = finalImg;
      state.didChange(image);
    });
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
                        Text(
                          L10n.of(context)!.canAddPhoto,
                          style: TextStyle(
                            color: AppColor.title,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        FormField(
                          builder: (FormFieldState<File> state) {
                            return GestureDetector(
                              onTap: () async {
                                imageUpload(state);
                              },
                              child: Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  shape: BoxShape.rectangle,
                                  border: Border.all(
                                    color: AppColor.paragraph,
                                    width: 1.0,
                                  ),
                                  borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                                  image: image != null
                                      ? DecorationImage(
                                          image: FileImage(image!),
                                          fit: BoxFit.cover,
                                        )
                                      : null,
                                ),
                                child: image != null
                                    ? null
                                    : Icon(
                                        Icons.image,
                                        size: 40,
                                        color: AppColor.paragraph,
                                      ),
                              ),
                            );
                          },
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
                        L10n.of(context)!.proceed,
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
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => ReplyScreen(
                                      order: deal,
                                      partner: deal.owner!,
                                      payment: deal.payment,
                                      isOwner: false,
                                      notCompleted: notCompleted!,
                                    ),
                                  ),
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
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => ReviewScreen(
                                      order: deal,
                                      partner: deal.owner!,
                                      payment: deal.payment,
                                      isOwner: false,
                                    ),
                                  ),
                                );
                              },
                            );
                          } else {
                            await Order.doerFinishDeal(
                              id: widget.id,
                              image: image != null ? base64Encode(image!.readAsBytesSync()) : null,
                              remarks: _controller.text,
                            ).then((value) {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => const DoDealRecordsScreen(tabIndex: 2),
                                ),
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
