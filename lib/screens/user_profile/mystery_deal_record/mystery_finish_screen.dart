import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_exif_rotation/flutter_exif_rotation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../widgets/layout_box.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/post_mystery_screen.dart';

class MysteryFinishScreen extends StatefulWidget {
  final int id;
  const MysteryFinishScreen({super.key, required this.id});

  @override
  State<MysteryFinishScreen> createState() => _MysteryFinishScreenState();
}

class _MysteryFinishScreenState extends State<MysteryFinishScreen> {
  File? image;
  final picker = ImagePicker();
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _formKey = GlobalKey<FormState>();
  void imageUpload(FormFieldState<File> state) async {
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );
    // 用户取消了选择
    if(pickedFile == null){
      return;
    }

    Directory tempDir = await getTemporaryDirectory();
    String filename = DateTime.timestamp().toString();
    String extension = path.extension(pickedFile.path).substring(1);
    File imageCopied = File('${tempDir.absolute.path}/$filename.$extension');
    imageCopied.writeAsBytesSync(File(pickedFile.path).readAsBytesSync());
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
                        final order = await MysteryOrderApi.getOrderById(orderId: widget.id);
                        if(order.orderStatus == MysteryOrderStatus.executing.id){
                          await MysteryOrderApi.finished(
                            orderId: widget.id,
                            completedRemark: _controller.text,
                            image: image != null ? base64Encode(image!.readAsBytesSync()) : null
                          );
                          if(context.mounted){
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => PostMysteryScreen(tabIndex: 2),
                              ),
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
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => PostMysteryScreen(tabIndex: 3),
                                ),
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
