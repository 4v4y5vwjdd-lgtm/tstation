import 'dart:io';

import 'package:deal/config/definition.dart';
import 'package:deal/models/user.dart';
import 'package:deal/screens/user_profile/info_edit/phone_number_change.dart';
import 'package:deal/screens/user_profile/info_edit/pwd_change.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:image_picker/image_picker.dart';
import 'package:deal/utils/toast.dart' as toast;

import 'package:deal/services/api.dart';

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

var isMale = false;

class InfoEdit extends StatefulWidget {
  const InfoEdit({super.key});

  @override
  State<InfoEdit> createState() => _InfoEditState();
}

class _InfoEditState extends State<InfoEdit> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  String selectedDate = '';
  final picker = ImagePicker();
  File? _image;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    // Initial value for form fields
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await User.fetchUserData();
      _usernameController.text = User.username;
      _lastnameController.text = User.lastname;
      _firstnameController.text = User.firstname;
      isMale = User.title;
      _dateController.text = User.dob;
      _emailController.text = User.email;
      _descriptionController.text = User.description!;
    });
    super.initState();
  }

  // Date select calendar popup
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_dateController.text),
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
      _dateController.text =
          selectedDate.substring(0, selectedDate.indexOf(' '));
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
            padding: const EdgeInsets.symmetric(horizontal: 11.5),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Row(
                    children: [
                      // Avatar
                      GestureDetector(
                        child: CircleAvatar(
                          radius: MediaQuery.of(context).size.width * 0.145,
                          backgroundImage: _image != null
                              ? FileImage(_image!)
                              : const AssetImage(
                                  'assets/images/default_avatar.png',
                                ) as ImageProvider<
                                  Object>?, // Cast for mismatch error
                        ),
                        onTap: () async {
                          final pickedFile = await picker.pickImage(
                              source: ImageSource.gallery);
                          if (pickedFile != null) {
                            setState(() {
                              _image = File(pickedFile.path);
                            });
                          } else {
                            if (context.mounted) toast.warn('沒有選擇相片');
                          }
                        },
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          // Username
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.65,
                            child: TextFormField(
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '必須填寫';
                                }
                                return null;
                              },
                              controller: _usernameController,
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
                        ],
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  // Date of Birth
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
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
                            controller: _dateController,
                          ),
                        ),
                        // Gender
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.2,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: isMale ? AppColor.theme : Colors.grey,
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
                                color: isMale ? AppColor.theme : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.2,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: !isMale ? AppColor.theme : Colors.grey,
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
                                color: !isMale ? AppColor.theme : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
                          controller: _lastnameController,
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
                          controller: _firstnameController,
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
                      controller: _emailController,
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
                    height: 20,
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
                          controller: _descriptionController,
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
                    height: 20,
                  ),
                  // Save changes
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!(_formKey.currentState as FormState).validate()) {
                          return;
                        }
                        var res = await Api().post(
                          path: '/api/user/update',
                          payload: {
                            'username': _usernameController.text,
                            'lastname': _lastnameController.text,
                            'firstname': _firstnameController.text,
                            'title': isMale ? 1 : 2,
                            'dob': _dateController.text,
                            'email': _emailController.text,
                            'des': _descriptionController.text,
                          },
                          headers: Api().defaultHeaders,
                        );

                        if (!res.success) {
                          toast.alert('發生錯誤');
                        } else {
                          toast.success('用戶資料已更新');
                          await User.fetchUserData().then((value) {
                            setState(() {});
                            Navigator.of(context).pop();
                          });
                        }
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
                    height: 14,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.45,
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
                        width: MediaQuery.of(context).size.width * 0.45,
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
                  ),
                  const SizedBox(
                    height: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
