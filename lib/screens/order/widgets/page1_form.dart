import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flow_builder/flow_builder.dart';

import '../../../config/definition.dart';
import '../../../styles/input_decorations.dart';
import '../../../utils/permission.dart';
import '../../../utils/validation.dart';
import '../../../widgets/category/components/category_form_field.dart';
import '../../../widgets/category/components/category_option.dart';
import '../models/new_order.dart';

import 'form_fields/photo_form_field.dart';
import 'titled_form_field.dart';

class Page1Form extends StatefulWidget {
  const Page1Form({super.key, this.onPrevious, this.onEntered, this.onNext});

  final VoidCallback? onPrevious;
  final VoidCallback? onEntered;
  final VoidCallback? onNext;

  @override
  State<Page1Form> createState() => _Page1FormState();
}

class _Page1FormState extends State<Page1Form> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<CategoryOption> _selectedCategories = [];
  List<File> _selectedImages = [];

  void _nextPressed() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    widget.onNext?.call();
    context.flow<NewOrder>().update((newOrder) => newOrder.copyWith(
          title: _titleController.text,
          price: double.parse(_priceController.text),
          categories: _selectedCategories,
          details: _contentController.text,
          images: _selectedImages,
        ));
  }

  void _completePressed() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    context.flow<NewOrder>().complete((newOrder) => newOrder.copyWith(
          title: _titleController.text,
          price: double.parse(_priceController.text),
          categories: _selectedCategories,
          details: _contentController.text,
          images: _selectedImages,
        ));
  }

  @override
  void initState() {
    widget.onEntered?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await storagePermission();
    });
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitledTextFormField.apad6(
              title: const Text('標題'),
              field: TextFormField(
                controller: _titleController,
                decoration: const OlDealtInputDecoration(
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 13.0,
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
            ),
            TitledTextFormField.apad6(
              title: const Text('價錢（會扣除10%）'),
              field: TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const OlDealtInputDecoration(
                  label: Text('港幣 HKD'),
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 13.0,
                    horizontal: 10.0,
                  ),
                ),
                validator: (String? value) {
                  if (value == '') {
                    return '必填';
                  } else if (!isNumeric(value!)) {
                    return '請輸入數字';
                  }
                  return null;
                },
              ),
            ),
            TitledTextFormField.apad6(
              title: const Text('類別'),
              field: CategoryFormField(
                capacity: 5,
                boxHeight: 38,
                onChanged: (categories) => _selectedCategories = categories,
                // validator: (val) => (val ?? []).isEmpty ? '最少選擇一個' : null,
              ),
            ),
            TitledTextFormField.apad6(
              title: const Text('內容'),
              field: TextFormField(
                controller: _contentController,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                decoration: const OlDealtInputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 13.0,
                    horizontal: 10.0,
                  ),
                ),
                minLines: 3,
                validator: (String? value) => null,
              ),
            ),
            TitledTextFormField.apad6(
              title: const Text('圖片'),
              field: PhotoFormField(
                boxWidth: 120,
                boxHeight: 120,
                onChanged: (images) => _selectedImages = images,
              ),
            ),
            TitledTextFormField.apad6(
              title: const Text('任務地點'),
              field: OutlinedButton(
                style: const ButtonStyle(
                  side: MaterialStatePropertyAll(
                      BorderSide(color: AppColor.primary)),
                ),
                onPressed: _nextPressed,
                child: const Text('選擇地點'),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _completePressed,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: const Text(
                    '提交',
                    style: TextStyle(color: Colors.white),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
