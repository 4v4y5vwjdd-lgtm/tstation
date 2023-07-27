import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flow_builder/flow_builder.dart';

import '../../../styles/input_decorations.dart';
import '../../../utils/validation.dart';
import '../../../widgets/category/components/category_form_field.dart';
import '../../../widgets/category/components/category_option.dart';
import '../models/new_order.dart';

import 'form_fields/photo_form_field.dart';
import 'titled_form_field.dart';

class Page1Form extends StatefulWidget {
  const Page1Form({super.key});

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
    context.flow<NewOrder>().update((newOrder) => newOrder.copyWith(
          title: _titleController.text,
          price: double.parse(_priceController.text),
          categories: _selectedCategories,
          details: _contentController.text,
          images: _selectedImages,
        ));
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
            TitledTextFormField.apad12(
              title: const Text('標題'),
              field: TextFormField(
                controller: _titleController,
                decoration: const OlDealtInputDecoration(),
                validator: (String? value) {
                  if (value == null || value.trim().length < 5) {
                    return '最少5個字';
                  }
                  return null;
                },
              ),
            ),
            TitledTextFormField.apad12(
              title: const Text('價錢（會扣除10%）'),
              field: TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.number,
                decoration: const OlDealtInputDecoration(label: Text('港幣 HKD')),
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
            TitledTextFormField.apad12(
              title: const Text('類別'),
              field: CategoryFormField(
                capacity: 5,
                boxHeight: 56,
                onChanged: (categories) => _selectedCategories = categories,
                // validator: (val) => (val ?? []).isEmpty ? '最少選擇一個' : null,
              ),
            ),
            TitledTextFormField.apad12(
              title: const Text('內容'),
              field: TextFormField(
                controller: _contentController,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                decoration: const OlDealtInputDecoration(),
                validator: (String? value) => null,
              ),
            ),
            TitledTextFormField.apad12(
              title: const Text('圖片'),
              field: PhotoFormField(
                boxWidth: 130,
                boxHeight: 130,
                onChanged: (images) => _selectedImages = images,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ElevatedButton(
                  onPressed: _nextPressed,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: Text('下一步'),
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}
