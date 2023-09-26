import 'dart:io';

import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../../utils/toast.dart' as toast;
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/order.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/scroll_behavior.dart';
import '../../styles/text.dart';
import '../../utils/validation.dart';
import '../../widgets/category/components/category_form_field.dart';
import '../../widgets/category/components/category_option.dart';
import '../../widgets/navigation.dart';

import 'models/new_order.dart';
import 'widgets/address_selection_button.dart';
import 'widgets/form_fields/photo_form_field.dart';
import 'widgets/titled_form_field.dart';

class OrderScreen extends StatefulWidget {
  const OrderScreen({super.key, this.order});

  final Order? order;

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<CategoryOption> _selectedCategories = [];
  List<File> _selectedImages = [];
  Address? _selectedAddress;

  NewOrder _getOrder() {
    return NewOrder(
      title: _titleController.text,
      price: double.tryParse(_priceController.text),
      categories: _selectedCategories,
      details: _contentController.text,
      images: _selectedImages,
      address: _selectedAddress,
    );
  }

  @override
  void initState() {
    _titleController.text = widget.order?.title ?? '';
    _priceController.text = widget.order?.price.toString() ?? '';
    _contentController.text = widget.order?.details ?? '';
    _selectedAddress = widget.order?.address;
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
    final word = L10n.of(context)!;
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
          widget.order != null ? '修改任務' : word.createDeal,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TitledTextFormField(
                  title: Text(word.title),
                  field: TextFormField(
                    maxLength: 30,
                    controller: _titleController,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {
                      // to update the counterText
                    }),
                    decoration: OlDealInputDecoration(
                      counterText: '${_titleController.text.length} / 30',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10.0,
                        horizontal: 10.0,
                      ),
                    ),
                    validator: (String? value) {
                      if (value == null || value.trim().length < 5) {
                        return word.orderTitleAlert;
                      }
                      return null;
                    },
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                ),
                TitledTextFormField(
                  title: Text(word.price),
                  field: TextFormField(
                    controller: _priceController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    decoration: const OlDealInputDecoration(
                      label: Text('港幣 HKD'),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: 10.0,
                        horizontal: 10.0,
                      ),
                    ),
                    validator: (String? value) {
                      if (value == '') {
                        return word.required;
                      } else if (!isNumeric(value)) {
                        return word.inputNumber;
                      }
                      return null;
                    },
                  ),
                  padding: const EdgeInsets.only(bottom: 6),
                ),
                TitledTextFormField(
                  title: Text(word.category),
                  field: CategoryFormField(
                    initialValues: widget.order?.categories,
                    capacity: 5,
                    boxHeight: 38,
                    onChanged: (categories) => _selectedCategories = categories,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                ),
                TitledTextFormField(
                  title: Text(word.content),
                  field: TextFormField(
                    maxLength: 500,
                    controller: _contentController,
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {
                      // to update the counterText
                    }),
                    maxLines: null,
                    keyboardType: TextInputType.multiline,
                    decoration: OlDealInputDecoration(
                      counterText: '${_contentController.text.length} / 500',
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 13.0,
                        horizontal: 10.0,
                      ),
                    ),
                    minLines: 3,
                    validator: (String? value) => null,
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                ),
                TitledTextFormField(
                  title: Text(word.photo),
                  field: PhotoFormField(
                    initialValues: widget.order?.imageUrls != null
                        ? {
                            'imageUrls': widget.order?.imageUrls,
                            'imageNames': widget.order?.imageNames,
                          }
                        : null,
                    boxWidth: 120,
                    boxHeight: 120,
                    onChanged: (images) => _selectedImages = images,
                  ),
                  padding: EdgeInsets.zero,
                ),
                // Column(
                //   crossAxisAlignment: CrossAxisAlignment.start,
                //   children: [
                //     TitledTextFormField(
                //       title: const Text('Testing相片'),
                //       field: Container(
                //         width: 120,
                //         height: 120,
                //         decoration: BoxDecoration(
                //           shape: BoxShape.rectangle,
                //           border: Border.all(
                //             color: Colors.grey,
                //             width: 1.0,
                //           ),
                //           borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                //         ),
                //         child: IconButton(
                //           icon: const Icon(Icons.add),
                //           onPressed: _openPicker,
                //         ),
                //       ),
                //       padding: EdgeInsets.zero,
                //     ),
                //     Row(
                //       children: [
                //         if (_selectedImagesHL.isNotEmpty)
                //           Expanded(
                //             child: SizedBox(
                //               height: 120,
                //               child: ListView(
                //                 scrollDirection: Axis.horizontal,
                //                 children: [
                //                   for (var img in _selectedImagesHL)
                //                     Container(
                //                       width: 120,
                //                       height: 120,
                //                       margin: const EdgeInsets.only(right: 20),
                //                       decoration: BoxDecoration(
                //                         shape: BoxShape.rectangle,
                //                         border: Border.all(
                //                           color: Colors.grey,
                //                           width: 1.0,
                //                         ),
                //                         borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                //                       ),
                //                       child: Image.file(img),
                //                     ),
                //                 ],
                //               ),
                //             ),
                //           )
                //       ],
                //     )
                //   ],
                // ),
                const SizedBox(
                  height: 5,
                ),
                AddressSelectionButton(
                  context: context,
                  order: _getOrder(),
                  onChanged: (order) {
                    _selectedAddress = order.address;
                  },
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      if (widget.order == null) {
                        Api()
                            .post(
                          path: '/api/order',
                          payload: _getOrder().toJson()..removeWhere((k, v) => v == null),
                        )
                            .then((res) {
                          context.loaderOverlay.hide();

                          if (res.success) {
                            Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => DealAppLayout(index: 4),
                                ),
                                (route) => false);
                          } else {
                            toast.warn(res.message);
                          }
                        }).onError((error, stackTrace) {
                          context.loaderOverlay.hide();
                        });
                      } else {
                        var order = _getOrder().toJson()..removeWhere((k, v) => v == null);
                        order['id'] = widget.order!.id;
                        Api()
                            .post(
                          path: '/api/order/update',
                          payload: order,
                        )
                            .then((res) {
                          context.loaderOverlay.hide();

                          if (res.success) {
                            Navigator.of(context).pop();
                          } else {
                            toast.warn(res.message);
                          }
                        }).onError((error, stackTrace) {
                          context.loaderOverlay.hide();
                        });
                      }
                    },
                    heroTag: null,
                    elevation: 0,
                    backgroundColor: AppColor.primary.withOpacity(0.7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    label: WhiteText(
                      widget.order != null ? '保存更改' : word.submit,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
