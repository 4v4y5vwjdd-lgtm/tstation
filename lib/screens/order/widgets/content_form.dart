import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';

import 'package:deal/widgets/image_source_dialog.dart';
import '../../../screens/order/widgets/titled_form_field.dart';
import '../../../styles/input_decoration.dart';
import '../../../utils/validation.dart';

class ContentForm extends StatefulWidget {
  const ContentForm({super.key});

  @override
  State<ContentForm> createState() => _ContentFormState();
}

class _ContentFormState extends State<ContentForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  List<XFile?> _selectedImages = [];

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 標題
          TitledTextFormField.apad8(
            title: Text('標題'),
            child: TextFormField(
              controller: _titleController,
              decoration: const DealtInputDecoration(),
              onChanged: (String text) {
                setState(() {});
              },
              validator: (String? value) => value?.trim() == '' ? '必填' : null,
            ),
          ),
          // 標題
          TitledTextFormField.apad8(
            title: Text('價錢（會扣除10%）'),
            child: TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const DealtInputDecoration(label: Text('港幣 HKD')),
              onChanged: (String text) {
                setState(() {});
              },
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
            title: Text('類別'),
            child: TextFormField(
              // controller: _passwdController,
              decoration: const DealtInputDecoration(),
              validator: (String? value) => null,
            ),
          ),
          TitledTextFormField.apad8(
            title: Text('內容'),
            child: TextFormField(
              controller: _contentController,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              decoration: const DealtInputDecoration(),
              validator: (String? value) => null,
            ),
          ),
          TitledTextFormField.apad8(
            title: Text('圖片'),
            child: ElevatedButton(
              onPressed: () async {
                showDialog<String>(
                  context: context,
                  builder: (BuildContext context) {
                    return ImageSourceDialog(
                      onSelected: (files) {
                        print(files);
                        Navigator.of(context, rootNavigator: true).pop();
                      },
                      multipleImages: true,
                    );
                  },
                );
              },
              child: Text('image'),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                },
                style: TextButton.styleFrom(foregroundColor: Colors.black),
                child: const Text('下一步'),
              )
            ],
          )
        ],
      ),
    );
  }
}
