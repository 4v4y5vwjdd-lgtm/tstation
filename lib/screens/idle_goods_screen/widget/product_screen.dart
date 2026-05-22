import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:keyboard_detection/keyboard_detection.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:requests/requests.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/idle/editable_product_image.dart';
import '../../../models/idle/product_model.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/validation.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/widgets/form_fields/photo_form_field.dart';
import '../../order/widgets/titled_form_field.dart';
import '../profile/user_provider.dart';
import 'package:provider/provider.dart';
/// Create and update order
class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key, this.product});

  final ProductModel? product;

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final User user = GetIt.instance.get<User>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  List<EditableProductImage>? images = [];
  bool _isLoading = true;
  bool _speedEnabled = false;

  final _keyboardController = KeyboardDetectionController();


  @override
  void initState() {
    _titleController.text = widget.product?.title ?? '';
    _priceController.text = widget.product?.price.toString() ?? '';
    _contentController.text = widget.product?.description ?? '';
    _contactController.text = widget.product?.contact ?? '';
    images = (widget.product?.images ?? [])
        .asMap()
      .entries.map((e) => EditableProductImage(
      url: e.value.url,
      path: e.value.path,
      sort: e.key
    ))
        .toList();
    super.initState();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KeyboardDetection(
      controller: _keyboardController,
      child: GestureDetector(
        onTap: () {
          closeKeyboard();
        },
        child: Scaffold(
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
              widget.product != null ? L10n.of(context)!.editItem : L10n.of(context)!.postItem2,
              style: const TextStyle(fontSize: 18.0, color: Colors.white),
            ),
            centerTitle: true,
          ),
          body: SafeArea(child: ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SafeArea(child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.title,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TextFormField(
                        maxLength: 30,
                        controller: _titleController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() {
                          // to update the counterText
                        }),
                        decoration: OlDealInputDecoration(
                          counterText: '${_titleController.text.length} / 30',
                          counterStyle: TextStyle(
                            color: AppColor.paragraph,
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (String? value) {
                          if (value == null || value.trim().length < 5) {
                            return L10n.of(context)!.orderTitleAlert;
                          }
                          return null;
                        },
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                    ),
                    const SizedBox(height: 12),
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.price,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TextFormField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                        ],
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        textInputAction: TextInputAction.done,
                        decoration: OlDealInputDecoration(
                          label: Text(L10n.of(context)!.hkd),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (String? value) {
                          if (value == '' || value == null) {
                            return L10n.of(context)!.required;
                          }
                          if (!isNumeric(value)) {
                            return L10n.of(context)!.inputNumber;
                          }
                          final parsed = double.tryParse(value);

                          if (parsed == null ||parsed > DealPriceLimits.maxHkd) {
                            return L10n.of(context)!.dealPriceTooHigh(DealPriceLimits.maxHkdDisplay);
                          }
                          return null;
                        },
                      ),
                      padding: const EdgeInsets.only(bottom: 6),
                    ),
                    const SizedBox(height: 32),
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.content,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TextFormField(
                        maxLength: 500,
                        controller: _contentController,
                        onChanged: (_) => setState(() {
                          // to update the counterText
                        }),
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        decoration: OlDealInputDecoration(
                          counterText: '${_contentController.text.length} / 500',
                          counterStyle: TextStyle(
                            color: AppColor.paragraph,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 13.0,
                            horizontal: 10.0,
                          ),
                        ),
                        minLines: 5,
                        validator: (String? value) => null,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 0),
                    ),
                    const SizedBox(height: 12),
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.contactInfo,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TextFormField(
                        controller: _contactController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        textInputAction: TextInputAction.done,
                        decoration: OlDealInputDecoration(
                          label: Text('WhatsApp / IG / Facebook / Email'),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 10.0,
                            horizontal: 10.0,
                          ),
                        ),
                        validator: (String? value) {
                          if (value == '' || value == null) {
                            return L10n.of(context)!.required;
                          }
                          return null;
                        },
                      ),
                      padding: const EdgeInsets.only(bottom: 6),
                    ),
                    const SizedBox(height: 32),
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.photoWithNumber(3),
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: PhotoFormField(
                        keyboardController: _keyboardController,
                        thumbnails: (widget.product?.images.isNotEmpty ?? false) ? widget.product?.images.map((e)=>Uri.parse(e.url)).toList() : null,
                        initialValues: widget.product?.images != null
                            ? {
                          'imageUrls': widget.product?.images.map((e)=>e.url).toList(),
                          'imageNames': widget.product?.images.map((e)=>e.path).toList(),
                        }
                            : null,
                        boxWidth: 120,
                        boxHeight: 120,
                        validator: (List<File>? files) {
                          if (files == null || files.isEmpty) {
                            return L10n.of(context)!.uploadImageRequired; // 或者使用国际化：L10n.of(context)!.xxx
                          }
                          return null;
                        },
                        onChanged: (files) {
                          setState(() {
                            images = files?.asMap().entries.map((e) {
                              return EditableProductImage(
                                file: e.value,
                                sort: e.key,
                              );
                            }).toList();
                          });
                        },
                        onLoaded: (isLoading) {
                          setState(() {
                            _isLoading = isLoading;
                          });
                        },
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(
                      height: 18,
                    ),
                    Row(
                      children: [
                        // 如果是编辑状态，左侧多展示一个“已售出”按钮
                        if (widget.product != null) ...[
                          Expanded(
                            child: CustomDealButton(
                              height: 48,
                              text: L10n.of(context)!.soldOut,
                              onPressed: _isLoading ? null : ()async{await _markAsSold();}, color: AppColor.secondary, isOutlined: false,),
                          ),
                          const SizedBox(width: 12), // 按钮之间的间距
                        ],

                        // 主提交按钮（发布 / 保存修改）
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: FloatingActionButton.extended(
                              onPressed: _isLoading
                                  ? null
                                  : () async { await _submit(); },
                              heroTag: null,
                              elevation: 0,
                              highlightElevation: 0,
                              backgroundColor: _isLoading
                                  ? AppColor.primary.withOpacity(0.3)
                                  : AppColor.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              label: Text(
                                widget.product != null ? L10n.of(context)!.save : L10n.of(context)!.publish,
                                style: TextStyle(
                                  color: _isLoading ? Colors.white.withOpacity(0.7) : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 15,
                    ),
                  ],
                ),
              ),
            )),
          )),
        ),
      ),
    );
  }
  Future<void> _markAsSold()async{
    final provider = context.read<MineProvider>();
    try{
      context.loaderOverlay.show();
      await provider.updateProductStatus(widget.product!, ProductStatus.sold);
    }catch(e){
      if(mounted) {
        context.loaderOverlay.hide();
      }
    }finally{
      if(mounted) {
        context.loaderOverlay.hide();
        Navigator.of(context).pop(true);
      }
    }
  }
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      context.loaderOverlay.show();

      if ((images == null || images!.isEmpty) && widget.product?.images != null) {
        images = widget.product!.images.asMap().entries.map((e) {
          return EditableProductImage(
            url: e.value.url,
            path: e.value.path,
            sort: e.key,
            // 保持 file 为 null，表明它是需要保留的原样老图
            file: null,
          );
        }).toList();
      }
      // =========================
      // 1. 统一排序，生成带有绝对顺序的图片映射表
      // =========================
      images?.sort((a, b) => a.sort.compareTo(b.sort));

      final imageConfigs = <Map<String, dynamic>>[];
      int newFileCounter = 0;


      // =========================
      // 2. build request
      // =========================
      final uri = Uri.https(AppConnectivity.appHost, '/api/idle/product/store');
      final request = http.MultipartRequest('POST', uri);
      request.headers.addAll(Api().defaultHeaders);

      request.fields['title'] = _titleController.text.trim();
      request.fields['price'] = _priceController.text.trim();
      request.fields['description'] = _contentController.text.trim();
      request.fields['contact'] = _contactController.text.trim();

      if (widget.product?.id != null) {
        request.fields['id'] = widget.product!.id.toString();
      }
      for (int i = 0; i < (images?.length ?? 0); i++) {
        final img = images![i];
        img.sort = i;

        if (img.file == null) {

          imageConfigs.add({
            'type': 'old',
            'url': img.url,
            'path': img.path,
            'sort': img.sort,
          });
        } else {

          final fileKey = 'new_file_$newFileCounter';
          imageConfigs.add({
            'type': 'new',
            'file_key': fileKey,
            'sort': img.sort,
          });


          request.files.add(
            await http.MultipartFile.fromPath(
              fileKey,
              img.file!.path,
            ),
          );
          newFileCounter++;
        }
      }

      // =========================
      // 3. 将包含新旧图顺序的完整配置清单传给后端
      // =========================
      request.fields['image_configs'] = jsonEncode(imageConfigs);

      // =========================
      // 4. send
      // =========================
      final response = await request.send();
      final res = await http.Response.fromStream(response);

      final dealResponse = DealResponse.fromJson(
        res.json(),
        ResponseInfo.fromResponse(res),
      );
      getIt.get<Logger>().d(dealResponse.success);
      if (dealResponse.success) {
        if(!mounted)return;
        context.loaderOverlay.hide();
         Navigator.of(context).pop(true);
        return;
      } else {
        debugPrint('Submit failed: $dealResponse');
      }
    } catch (e) {
      debugPrint('submit error: $e');
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
        setState(() => _isLoading = false);
      }
    }
  }

}
