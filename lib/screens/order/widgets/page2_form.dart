import 'package:flutter/material.dart';

import '../../../styles/input_decoration.dart';
import '../../../utils/validation.dart';
import '../models/category_option.dart';
import 'form_fields/category_form_field.dart';
import 'form_fields/photo_form_field.dart';
import 'titled_form_field.dart';

class Page2Form extends StatefulWidget {
  const Page2Form({
    super.key,
    required this.formKey,
  });

  final GlobalKey<FormState> formKey;

  @override
  State<Page2Form> createState() => _Page2FormState();
}

class _Page2FormState extends State<Page2Form> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<CategoryOption> _selectedCategories = [];
  List<Image> _selectedImages = [];

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題
          TitledTextFormField.apad8(
            title: const Text('標題'),
            field: TextFormField(
              controller: _titleController,
              decoration: const DealtInputDecoration(),
              onChanged: (String text) {
                setState(() {});
              },
              validator: (String? value) {
                if (value == null || value.trim().length < 5) {
                  return '最少5個字';
                }
                return null;
              },
            ),
          ),
          // 標題
          TitledTextFormField.apad8(
            title: const Text('價錢（會扣除10%）'),
            field: TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const DealtInputDecoration(label: Text('港幣 HKD')),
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
          TitledTextFormField.apad8(
            title: const Text('類別'),
            field: CategoryFormField(
              boxHeight: 56,
              onChanged: (categories) => _selectedCategories = categories,
              // validator: (val) => (val ?? []).isEmpty ? '最少選擇一個' : null,
            ),
          ),
          TitledTextFormField.apad8(
            title: const Text('內容'),
            field: TextFormField(
              controller: _contentController,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              decoration: const DealtInputDecoration(),
              validator: (String? value) => null,
            ),
          ),
          TitledTextFormField.apad8(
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
                onPressed: () => null,
                style: TextButton.styleFrom(foregroundColor: Colors.black),
                child: Text('下一步'),
              )
            ],
          )
        ],
      ),
    );
  }
}
