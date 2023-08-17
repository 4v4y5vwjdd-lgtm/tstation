import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:deal/styles/scroll_behavior.dart';

import 'package:deal/utils/permission.dart';
import 'package:deal/widgets/image_source_dialog.dart';
import 'package:flutter/material.dart';

import 'package:email_validator/email_validator.dart';
import 'package:get_it/get_it.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../config/definition.dart';
import '../../../enums/user_title.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../utils/toast.dart' as toast;

import '../../../widgets/navigation.dart';
import 'phone_number_change_screen.dart';
import 'pwd_change_screen.dart';

GetIt _getIt = GetIt.instance;

class InfoEditScreen extends StatefulWidget {
  const InfoEditScreen({
    super.key,
    required this.passedInAvatar,
  });
  final File passedInAvatar;

  @override
  State<InfoEditScreen> createState() => _InfoEditScreenState();
}

class _InfoEditScreenState extends State<InfoEditScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _firstnameController = TextEditingController();
  final TextEditingController _lastnameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  String _selectedDate = '';
  File? _image;
  String? _imageUpload;
  bool _isMale = false;
  bool onDesExeption = false;

  void _selectPhoto(FormFieldState<File> state) {
    showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return ImageSourceDialog(
          onSelected: (images) {
            if (context.mounted) {
              Navigator.of(context).pop();
            }

            images.then((imageFiles) {
              setState(() {
                _image = imageFiles![0];
                state.didChange(_image);
              });
            });
          },
          count: 1,
        );
      },
    );
  }

  User user = _getIt.get<User>();
  @override
  void initState() {
    // Initial value for form fields
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _usernameController.text = user.username;
      _lastnameController.text = user.lastname ?? '';
      _firstnameController.text = user.firstname ?? '';
      _isMale = user.title == UserTitle.mr;
      _dateController.text = user.dob;
      _emailController.text = user.email ?? '';
      _descriptionController.text = user.description ?? '';
      setState(() {});
    });
    _image = widget.passedInAvatar;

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
          child: FutureBuilder(
            future: user.fetchUserData(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Avatar
                            FormField(
                              builder: (FormFieldState<File> state) {
                                return GestureDetector(
                                  child: Padding(
                                    padding:
                                        const EdgeInsets.fromLTRB(22, 15, 0, 0),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.15,
                                          backgroundImage: FileImage(_image!),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                              0, 95, 0, 0),
                                          child: Icon(
                                            Icons.edit,
                                            size: 18,
                                            color: AppColor.theme,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  onTap: () async {
                                    final perms = {
                                      'storage': await requestStoragePerm(
                                          openSetting: false),
                                      'camera': await requestCameraPerm(
                                          openSetting: false)
                                    };
                                    const denieds = [
                                      PermissionStatus.denied,
                                      PermissionStatus.permanentlyDenied,
                                    ];

                                    for (var permission in perms.keys) {
                                      if (denieds.contains(perms[permission])) {
                                        toast.warn('未能取得 $permission 權限');
                                        return;
                                      }
                                    }
                                    _selectPhoto(state);
                                  },
                                );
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
                                  width:
                                      MediaQuery.of(context).size.width * 0.44,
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.44,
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
                                    color:
                                        _isMale ? AppColor.theme : Colors.grey,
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
                                    color:
                                        _isMale ? AppColor.theme : Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.2,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color:
                                        !_isMale ? AppColor.theme : Colors.grey,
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
                                    color:
                                        !_isMale ? AppColor.theme : Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
                              width: MediaQuery.of(context).size.width * 0.44,
                              child: TextFormField(
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return '必須填寫';
                                  }
                                  return null;
                                },
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                controller: _lastnameController,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.zero,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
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
                              width: MediaQuery.of(context).size.width * 0.44,
                              child: TextFormField(
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return '必須填寫';
                                  }
                                  return null;
                                },
                                textCapitalization:
                                    TextCapitalization.sentences,
                                autovalidateMode:
                                    AutovalidateMode.onUserInteraction,
                                controller: _firstnameController,
                                decoration: InputDecoration(
                                  contentPadding: EdgeInsets.zero,
                                  floatingLabelBehavior:
                                      FloatingLabelBehavior.always,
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
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.zero,
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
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
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    controller: _descriptionController,
                                    maxLines: 5,
                                    minLines: 5,
                                    keyboardType: TextInputType.multiline,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 12,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: onDesExeption
                                              ? const Color.fromARGB(
                                                  255, 212, 58, 47)
                                              : Colors.grey,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 1.8,
                                          color: onDesExeption
                                              ? const Color.fromARGB(
                                                  255, 212, 58, 47)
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
                                            color: Color.fromARGB(
                                                255, 201, 55, 44),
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
                              if (!(_formKey.currentState as FormState)
                                      .validate() ||
                                  onDesExeption) {
                                return;
                              }
                              _imageUpload =
                                  base64Encode(_image!.readAsBytesSync());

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
                                  'photo': _imageUpload,
                                },
                                headers: Api().defaultHeaders,
                              );

                              if (!res.success) {
                                toast.alert('發生錯誤');
                              } else {
                                toast.success('用戶資料已更新');

                                // Avoid circle avatar null display bug when decoding
                                await user.fetchUserData();
                                setState(() {
                                  user.avatar = null;
                                });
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
                                        return const PhoneNumberChangeScreen();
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
                                        return const PwdChangeScreen();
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
                );
              } else {
                return SizedBox(
                  height: MediaQuery.of(context).size.height * 0.9,
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                );
              }
            },
          ),
        ),
      ),
    );
  }
}
