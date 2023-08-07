import 'dart:io';

import 'package:deal/config/definition.dart';
import 'package:deal/models/user.dart';
import 'package:deal/screens/user_profile/info_edit/phone_number_change.dart';
import 'package:deal/screens/user_profile/info_edit/pwd_change.dart';
import 'package:deal/widgets/navigation.dart';
import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
// import 'package:image_picker/image_picker.dart';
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

var _isMale = true;

class InfoEdit extends StatefulWidget {
  const InfoEdit({super.key});

  @override
  State<InfoEdit> createState() => _InfoEditState();
}

class _InfoEditState extends State<InfoEdit> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  String _selectedDate = '';
  // final _picker = ImagePicker();
  File? _image;
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  bool onDesExeption = false;

  @override
  void initState() {
    // Initial value for form fields
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _usernameController.text = User.username;
      _lastnameController.text = User.lastname ?? '';
      _firstnameController.text = User.firstname ?? '';
      _isMale = User.title;
      _dateController.text = User.dob;
      _emailController.text = User.email ?? '';
      _descriptionController.text = User.description ?? '';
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
    if (picked != null && picked.toString() != _selectedDate) {
      _selectedDate = picked.toString();
      _dateController.text =
          _selectedDate.substring(0, _selectedDate.indexOf(' '));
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Avatar
                      GestureDetector(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(30, 15, 0, 0),
                          child: CircleAvatar(
                            radius: MediaQuery.of(context).size.width * 0.15,
                            backgroundImage: _image != null
                                ? FileImage(_image!)
                                : const AssetImage(
                                    'assets/images/user_profile.jpg',
                                  ) as ImageProvider<
                                    Object>?, // Cast for mismatch error
                          ),
                        ),
                        onTap: () async {
                          // TODO: Upload image as user avatar
                          // final pickedFile = await picker.pickImage(
                          //     source: ImageSource.gallery);
                          // if (pickedFile != null) {
                          //   setState(() {
                          //     _image = File(pickedFile.path);
                          //   });
                          // } else {
                          //   if (context.mounted) toast.warn('沒有選擇相片');
                          // }
                        },
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const SizedBox(
                            height: 10,
                          ),
                          // Username
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.45,
                            child: TextFormField(
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return '必須填寫';
                                }
                                if (value.length > 15) {
                                  return '用戶名稱不可多於15個字元';
                                }
                                return null;
                              },
                              controller: _usernameController,
                              autovalidateMode:
                                  AutovalidateMode.onUserInteraction,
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
                    height: 12,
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
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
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
                                color: _isMale ? AppColor.theme : Colors.grey,
                              ),
                              splashFactory: NoSplash.splashFactory,
                            ),
                            onPressed: () {
                              if (!_isMale) {
                                setState(() {
                                  _isMale = true;
                                });
                              }
                            },
                            child: Text(
                              '先生',
                              style: TextStyle(
                                color: _isMale ? AppColor.theme : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.2,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: !_isMale ? AppColor.theme : Colors.grey,
                              ),
                              splashFactory: NoSplash.splashFactory,
                            ),
                            onPressed: () {
                              if (_isMale) {
                                setState(() {
                                  _isMale = false;
                                });
                              }
                            },
                            child: Text(
                              '小姐',
                              style: TextStyle(
                                color: !_isMale ? AppColor.theme : Colors.grey,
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
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          controller: _lastnameController,
                          textCapitalization: TextCapitalization.sentences,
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
                          textCapitalization: TextCapitalization.sentences,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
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
                      autovalidateMode: AutovalidateMode.onUserInteraction,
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
                      Stack(
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width,
                            padding: EdgeInsets.only(
                              bottom: onDesExeption ? 25 : 10,
                            ),

                            /// Custom validator for removing the message's default leading padding
                            /// See: https://stackoverflow.com/questions/71654017/flutter-is-it-possible-to-change-textformfield-errortext-padding
                            child: TextFormField(
                              validator: (value) {
                                setState(() {
                                  onDesExeption = false;
                                });
                                if (value!.length > 800) {
                                  setState(() {
                                    onDesExeption = true;
                                  });
                                  return null;
                                }
                                return null;
                              },
                              textCapitalization: TextCapitalization.sentences,
                              controller: _descriptionController,
                              maxLines: 5,
                              minLines: 5,
                              keyboardType: TextInputType.multiline,
                              decoration: InputDecoration(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 12,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    color: onDesExeption
                                        ? const Color.fromARGB(255, 212, 58, 47)
                                        : Colors.grey,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderSide: BorderSide(
                                    width: 1.8,
                                    color: onDesExeption
                                        ? const Color.fromARGB(255, 212, 58, 47)
                                        : AppColor.theme,
                                  ),
                                ),
                              ),
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          onDesExeption
                              ? const Positioned(
                                  bottom: 0,
                                  child: Text(
                                    '自我介紹不可多於800個字元',
                                    style: TextStyle(
                                      color: Color.fromARGB(255, 201, 55, 44),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                )
                              : Container()
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  // Save changes
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!(_formKey.currentState as FormState).validate() ||
                            onDesExeption) {
                          return;
                        }
                        var res = await Api().post(
                          path: '/api/user/update',
                          payload: {
                            'username': _usernameController.text,
                            'lastname': _lastnameController.text,
                            'firstname': _firstnameController.text,
                            'title_id': _isMale ? 1 : 2,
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
                          await User.fetchUserData();
                          if (context.mounted) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) {
                                  return DealAppLayout(index: 4);
                                },
                              ),
                              (route) => false,
                            );
                          }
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
