import 'dart:io';

import 'package:deal/config/definition.dart';
import 'package:deal/screens/user_profile/info_edit/phone_number_change.dart';
import 'package:deal/screens/user_profile/info_edit/pwd_change.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:deal/utils/toast.dart' as toast;

GetIt getIt = GetIt.instance;

class DisableScrollGlow extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}

class InfoEdit extends StatefulWidget {
  const InfoEdit({super.key});

  @override
  State<InfoEdit> createState() => _InfoEditState();
}

class _InfoEditState extends State<InfoEdit> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  String selectedDate = '';
  final TextEditingController _date = TextEditingController();
  bool isMale = false;
  final picker = ImagePicker();
  File? _image;

  @override
  // TODO: Get default user information through API
  void initState() {
    _date.text = '2000-01-31';
    super.initState();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_date.text),
      firstDate: DateTime(0),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColor.primary, // header background color
              onPrimary: Colors.white, // header text color
              onSurface: Colors.black, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColor.primary, // button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked.toString() != selectedDate) {
      selectedDate = picked.toString();
      _date.text = selectedDate.substring(0, selectedDate.indexOf(' '));
    }
    setState(() {});
  }

  Future getImageFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      _image = File(pickedFile.path);
    } else {
      if (context.mounted) toast.warn('沒有選擇相片');
    }
    setState(() {});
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
        title: const Text(
          '賬號設定',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(11.5),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      // Avatar
                      GestureDetector(
                        child: CircleAvatar(
                          radius: 50.0,
                          backgroundImage: _image != null
                              ? FileImage(_image!)
                              : const AssetImage(
                                  'assets/images/default_avatar.png',
                                ) as ImageProvider<
                                  Object>?, // Cast for mismatch error
                        ),
                        onTap: () async {
                          await getImageFromGallery();
                        },
                      ),
                      Column(
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          // Username
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.7,
                            child: TextFormField(
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '必須填寫';
                                }
                                return null;
                              },
                              initialValue: 'Balloon',
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.zero,
                                floatingLabelBehavior:
                                    FloatingLabelBehavior.always,
                                labelText: '用戶名稱',
                                labelStyle: TextStyle(
                                  color: AppColor.theme,
                                  fontSize: 16,
                                ),
                              ),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                          // Date of birth
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.7,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.35,
                                  child: TextFormField(
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return '必須填寫';
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      contentPadding: EdgeInsets.zero,
                                      floatingLabelBehavior:
                                          FloatingLabelBehavior.always,
                                      labelText: '生日',
                                      labelStyle: TextStyle(
                                        color: AppColor.theme,
                                        fontSize: 16,
                                      ),
                                    ),
                                    style: const TextStyle(fontSize: 16),
                                    keyboardType: TextInputType.none,
                                    onTap: () => _selectDate(context),
                                    controller: _date,
                                  ),
                                ),
                                // Gender
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color:
                                          isMale ? AppColor.theme : Colors.grey,
                                    ),
                                    splashFactory: NoSplash.splashFactory,
                                  ),
                                  onPressed: () {
                                    if (!isMale) {
                                      setState(() {
                                        isMale = true;
                                      });
                                    }
                                  },
                                  child: Text(
                                    '先生',
                                    style: TextStyle(
                                      color:
                                          isMale ? AppColor.theme : Colors.grey,
                                    ),
                                  ),
                                ),
                                OutlinedButton(
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(
                                      color: !isMale
                                          ? AppColor.theme
                                          : Colors.grey,
                                    ),
                                    splashFactory: NoSplash.splashFactory,
                                  ),
                                  onPressed: () {
                                    if (isMale) {
                                      setState(() {
                                        isMale = false;
                                      });
                                    }
                                  },
                                  child: Text(
                                    '小姐',
                                    style: TextStyle(
                                      color: !isMale
                                          ? AppColor.theme
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  // Last name
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '必須填寫';
                            }
                            return null;
                          },
                          initialValue: 'Balloon',
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelText: '姓氏',
                            labelStyle: TextStyle(
                              color: AppColor.theme,
                              fontSize: 16,
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                      // First name
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
                        child: TextFormField(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '必須填寫';
                            }
                            return null;
                          },
                          initialValue: 'Solution',
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelText: '名字',
                            labelStyle: TextStyle(
                              color: AppColor.theme,
                              fontSize: 16,
                            ),
                          ),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  // Email
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: TextFormField(
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return '必須填寫';
                        }
                        if (!EmailValidator.validate(value)) {
                          return '請輸入有效的電郵地址';
                        }
                        return null;
                      },
                      initialValue: 'senny@balloonsolution.com.hk',
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        contentPadding: EdgeInsets.zero,
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        labelText: '電郵地址',
                        labelStyle: TextStyle(
                          color: AppColor.theme,
                          fontSize: 16,
                        ),
                      ),
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  // Intro
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              '自我介紹',
                              style: TextStyle(
                                color: AppColor.theme,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: TextFormField(
                          initialValue: '我就係😎🎈',
                          maxLines: null,
                          minLines: 5,
                          keyboardType: TextInputType.multiline,
                          decoration: const InputDecoration(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(),
                          ),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  // Save changes
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: ElevatedButton(
                      onPressed: () {
                        if (!(_formKey.currentState as FormState).validate()) {
                          return;
                        }
                        Navigator.pop(context);
                      },
                      child: const Text(
                        '保存更改',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return const PhoneNumberChange();
                                },
                              ),
                            );
                          },
                          child: const Text(
                            '更改電話號碼',
                            style: TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.46,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) {
                                  return const PwdChange();
                                },
                              ),
                            );
                          },
                          child: const Text(
                            '更改密碼',
                            style: TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
