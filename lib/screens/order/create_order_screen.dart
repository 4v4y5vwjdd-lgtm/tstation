import 'dart:io';

import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import 'package:deal/screens/order/address_selection_button.dart';

import '../../config/definition.dart';
import '../../models/address.dart';
import '../../services/api.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart' as toast;
import '../../utils/validation.dart';
import '../../widgets/category/components/category_form_field.dart';
import '../../widgets/category/components/category_option.dart';
import '../../widgets/toggle_formfield.dart';

import 'map_address_select_screen.dart';
import 'models/new_order.dart';
import 'widgets/form_fields/photo_form_field.dart';
import 'widgets/titled_form_field.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<CategoryOption> _selectedCategories = [];
  List<File> _selectedImages = [];
  Address? _selectedAddress;
  int? _radius;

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

  Widget _selectLocationWidgets() {
    if (_selectedAddress != null) {
      return TitledTextFormField.nopad(
        title: const Text('任務地點'),
        field: Column(
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    setState(() {
                      _selectedAddress = _radius = null;
                    });
                  },
                  icon: const Icon(
                    Icons.close,
                    color: Colors.grey,
                  ),
                ),
                Expanded(
                  child: TextFormField(
                    style: const TextStyle(color: AppColor.primary),
                    decoration: const InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      errorBorder: UnderlineInputBorder(),
                    ),
                    readOnly: true,
                    enabled: true,
                    initialValue: _selectedAddress!.name,
                  ),
                ),
              ],
            ),
            if (_selectedAddress.runtimeType == MapAddress)
              ToggleFormField(
                title: const Text.rich(
                  TextSpan(children: [
                    TextSpan(text: '指定範圍'),
                    TextSpan(
                      text: '\n用戶要在你選的地點800米範圍內才可申請',
                      style: TextStyle(color: AppColor.hint, fontSize: 11),
                    ),
                  ]),
                ),
                initialValue: _radius != 0,
                onChanged: (value) {
                  _radius = value! ? 800 : 0;
                },
              ),
          ],
        ),
        spacing: 0.0,
      );
    } else {
      return TitledTextFormField.nopad(
        title: const Text('任務起點'),
        field: OutlinedButton(
          style: const ButtonStyle(
            side: MaterialStatePropertyAll(BorderSide(color: AppColor.primary)),
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) {
                  return MapAddressSelectScreen(
                    order: _getOrder(),
                    onClosed: (order) {
                      setState(() {
                        _selectedAddress = order.address;
                      });
                    },
                  );
                },
              ),
            );
          },
          child: const Text('選擇地點'),
        ),
        spacing: 0.0,
      );
    }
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
            Navigator.of(context).popUntil((route) => route.isFirst);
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
                padding: const EdgeInsets.symmetric(vertical: 6.0),
              ),
              TitledTextFormField(
                title: const Text('類別'),
                field: CategoryFormField(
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
                  boxWidth: 120,
                  boxHeight: 120,
                  onChanged: (images) => _selectedImages = images,
                ),
                padding: const EdgeInsets.symmetric(vertical: 6.0),
              ),
              const SizedBox(
                height: 5,
              ),
              // _selectLocationWidgets(),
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
                    print(_getOrder());
                    return;
                    if (!_formKey.currentState!.validate()) return;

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
