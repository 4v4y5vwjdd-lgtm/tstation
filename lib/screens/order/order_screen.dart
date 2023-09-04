import 'dart:io';

import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../../utils/toast.dart' as toast;
import '../../models/address.dart';
import '../../models/order.dart';
import '../../services/api.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/validation.dart';
import '../../widgets/category/components/category_form_field.dart';
import '../../widgets/category/components/category_option.dart';
import '../user_profile/deal_record_screen/created_deal_screen.dart';

import 'models/new_order.dart';
import 'widgets/address_selection_button.dart';
import 'widgets/form_fields/photo_form_field.dart';
import 'widgets/titled_form_field.dart';

class OrderScreen extends StatefulWidget {
  final Order? order;
  const OrderScreen({
    super.key,
    this.order,
  });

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
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text('建立任務',
            style: TextStyle(fontSize: 18.0, color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TitledTextFormField(
                title: const Text('標題'),
                field: TextFormField(
                  maxLength: 30,
                  controller: _titleController,
                  onChanged: (_) => setState(() {}),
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
                      return '最少5個字';
                    }
                    return null;
                  },
                ),
                padding: const EdgeInsets.symmetric(vertical: 6.0),
              ),
              TitledTextFormField(
                title: const Text('價錢'),
                field: TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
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
                      return '必填';
                    } else if (!isNumeric(value)) {
                      return '請輸入數字';
                    }
                    return null;
                  },
                ),
                padding: const EdgeInsets.only(bottom: 6),
              ),
              TitledTextFormField(
                title: const Text('類別'),
                field: CategoryFormField(
                  initialValues: widget.order?.categories,
                  capacity: 5,
                  boxHeight: 38,
                  onChanged: (categories) => _selectedCategories = categories,
                ),
                padding: const EdgeInsets.symmetric(vertical: 6.0),
              ),
              TitledTextFormField(
                title: const Text('內容'),
                field: TextFormField(
                  maxLength: 500,
                  controller: _contentController,
                  onChanged: (_) => setState(() {}),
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
                title: const Text('圖片'),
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
              const SizedBox(
                height: 5,
              ),
              AddressSelectionButton(
                order: _getOrder(),
                onChanged: (order) {
                  _selectedAddress = order.address;
                },
              ),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (!_formKey.currentState!.validate()) return;
                    if (widget.order != null) {
                      return;
                    }

                    Api()
                        .post(
                            path: '/api/order',
                            payload: _getOrder().toJson()
                              ..removeWhere((k, v) => v == null))
                        .then((res) {
                      context.loaderOverlay.hide();

                      if (res.success) {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const CreatedDealScreen(
                              tabindex: 0,
                            ),
                          ),
                        );
                      } else {
                        toast.warn(res.message);
                      }
                    }).onError((error, stackTrace) {
                      context.loaderOverlay.hide();
                    });
                  },
                  child: const WhiteText('提交'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
